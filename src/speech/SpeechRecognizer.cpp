#include "SpeechRecognizer.h"
#include "SpokenReference.h"
#include <atomic>
#include <QElapsedTimer>
#include <QtConcurrentRun>
#include <QThread>
#include <whisper.h>
#ifdef Q_OS_WIN
#include <qt_windows.h>
#endif

struct SpeechRecognizer::Engine {
    whisper_context *context = nullptr;
    std::atomic_bool cancelled = false;
    QByteArray language;

    ~Engine() {
        if (context) {
            whisper_free(context);
        }
    }
};

SpeechRecognizer::SpeechRecognizer(QObject *parent)
    : QObject(parent) {
    connect(&m_watcher, &QFutureWatcher<Result>::finished, this, [this] {
        m_busy = false;
        if (m_jobGeneration != m_generation) {
            return;
        }
        const auto result = m_watcher.result();
        if (!result.error.isEmpty()) {
            emit failed(result.error);
        } else if (result.loading) {
            emit prepared();
        } else {
            emit transcript(result.text, result.milliseconds);
        }
    });
}

SpeechRecognizer::~SpeechRecognizer() {
    stop();
    m_watcher.waitForFinished();
}

void SpeechRecognizer::stop() {
    ++m_generation;
    if (m_engine) {
        m_engine->cancelled = true;
        m_engine.reset();
    }
}

void SpeechRecognizer::prepare(const QString &path, const QString &language) {
#if defined(Q_OS_WIN) && defined(Q_PROCESSOR_X86_64)
    // The packaged x64 CPU kernels use AVX2. Fail safely on older hardware/OS,
    // before entering the third-party runtime (PF_AVX2, Windows 10 2004+).
    if (!IsProcessorFeaturePresent(40)) {
        emit failed(
            "Local speech needs an AVX2-capable processor and Windows 10 version 2004 or later.");
        return;
    }
#endif
    if (busy()) {
        emit failed("Recognition is stopping. Try Start listening again in a moment.");
        return;
    }
    stop();
    m_engine = std::make_shared<Engine>();
    m_engine->language = language.toUtf8();
    const auto engine = m_engine;
    m_jobGeneration = m_generation;
    m_busy = true;
    m_watcher.setFuture(QtConcurrent::run([engine, path] {
        auto params = whisper_context_default_params();
        // Metal on Apple Silicon; other builds use the portable CPU backend.
        params.use_gpu = true;
        engine->context = whisper_init_from_file_with_params(path.toUtf8().constData(), params);
        Result result;
        result.loading = true;
        if (!engine->context) {
            result.error = "Could not load the speech model. Free memory and try again.";
        } else if (!whisper_is_multilingual(engine->context)) {
            result.error = "A multilingual speech model is required for Telugu and English.";
        } else if (!engine->cancelled) {
            auto warm = whisper_full_default_params(WHISPER_SAMPLING_GREEDY);
            warm.n_threads = qBound(1, QThread::idealThreadCount() / 2, 4);
            warm.language = "en";
            warm.audio_ctx = 256;
            warm.max_tokens = 1;
            warm.no_context = warm.no_timestamps = true;
            warm.print_special = warm.print_progress = warm.print_realtime = warm.print_timestamps
                = false;
            warm.temperature_inc = 0;
            warm.abort_callback
                = [](void *data) { return static_cast<Engine *>(data)->cancelled.load(); };
            warm.abort_callback_user_data = engine.get();
            const QVector<float> silence(16000, 0);
            if (whisper_full(engine->context, warm, silence.constData(), silence.size()) != 0
                && !engine->cancelled) {
                result.error = "Could not prepare speech recognition. Free memory and try again.";
            }
        }
        return result;
    }));
}

void SpeechRecognizer::transcribe(QVector<float> samples) {
    if (busy() || !m_engine || !m_engine->context || samples.isEmpty()) {
        return;
    }
    const auto engine = m_engine;
    m_jobGeneration = m_generation;
    m_busy = true;
    m_watcher.setFuture(QtConcurrent::run([engine, samples = std::move(samples)] {
        QElapsedTimer timer;
        timer.start();
        Result result;
        auto params = whisper_full_default_params(WHISPER_SAMPLING_GREEDY);
        params.n_threads = qBound(1, QThread::idealThreadCount() / 2, 4);
        params.language = engine->language.constData();
        params.translate = false;
        params.no_context = true;
        // These are completed voice windows. Timestamp/end-of-segment decoding
        // lets the model stop at the spoken phrase instead of repeating its tail.
        params.no_timestamps = false;
        params.single_segment = false;
        params.max_tokens = 96;
        // Encode a short live window, rather than 30 seconds of zero padding.
        params.audio_ctx
            = qMin(whisper_n_audio_ctx(engine->context), qMax(256, int(samples.size() / 320) + 64));
        params.print_special = params.print_progress = params.print_realtime
            = params.print_timestamps = false;
        params.temperature_inc = 0; // No expensive fallback passes during a live service.
        params.greedy.best_of = 1;
        params.suppress_nst = true;
        params.abort_callback
            = [](void *data) { return static_cast<Engine *>(data)->cancelled.load(); };
        params.abort_callback_user_data = engine.get();
        const auto decodedText = [&] {
            QString text;
            for (int i = 0; i < whisper_full_n_segments(engine->context); ++i) {
                text += QString::fromUtf8(whisper_full_get_segment_text(engine->context, i));
            }
            return text.simplified().left(1000);
        };
        int code = 0;
        if (engine->language == "auto") {
            code = whisper_pcm_to_mel(
                engine->context, samples.constData(), samples.size(), params.n_threads);
            QVector<float> probabilities(whisper_lang_max_id() + 1, 0);
            if (code == 0 && !engine->cancelled) {
                code = whisper_lang_auto_detect(
                    engine->context, 0, params.n_threads, probabilities.data());
                if (code >= 0) {
                    // Auto means the two supported spoken languages. Very short
                    // Telugu references are otherwise often decoded in Tamil script.
                    params.language = probabilities[whisper_lang_id("te")]
                            > probabilities[whisper_lang_id("en")]
                        ? "te"
                        : "en";
                    code = engine->cancelled ? -1
                                             : whisper_full(engine->context, params, nullptr, 0);
                    if (code == 0 && !engine->cancelled) {
                        result.text = decodedText();
                        // Three-word Telugu references can look English to language
                        // detection. Try the other supported language only when the
                        // first pass found no complete reference. Keep its transcript
                        // unless the second pass actually recovers a reference.
                        if (SpokenReference::extract(result.text, {}).isEmpty()) {
                            params.language = QByteArray(params.language) == "te" ? "en" : "te";
                            const int alternateCode = whisper_full(
                                engine->context, params, samples.constData(), samples.size());
                            if (alternateCode == 0 && !engine->cancelled) {
                                const auto alternate = decodedText();
                                if (!SpokenReference::extract(alternate, {}).isEmpty()) {
                                    result.text = alternate;
                                }
                            }
                        }
                    }
                }
            }
        } else {
            code = whisper_full(engine->context, params, samples.constData(), samples.size());
            if (code == 0 && !engine->cancelled) {
                result.text = decodedText();
            }
        }
        if (!engine->cancelled) {
            if (code != 0) {
                result.error = "Speech recognition failed. Stop and restart listening.";
            }
        }
        result.milliseconds = timer.elapsed();
        return result;
    }));
}
