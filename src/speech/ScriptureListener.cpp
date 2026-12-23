#include "ScriptureListener.h"
#include "ContentLibrary.h"
#include "QuickAddController.h"
#include "SpokenReference.h"
#include <QCoreApplication>
#include <QPermissions>
#include <QSettings>

ScriptureListener::ScriptureListener(
    ContentLibrary *content, QuickAddController *preview, QObject *parent)
    : QObject(parent)
    , m_content(content)
    , m_preview(preview) {
    m_clock.start();
    configureBibles(QSettings().value("ScriptureSession/bible").toString(),
        QSettings().value("ScriptureSession/second").toString());
    connect(&m_devices, &QMediaDevices::audioInputsChanged, this, [this] {
        emit devicesChanged();
        if (m_active || m_starting) {
            bool found = false;
            for (const auto &device : QMediaDevices::audioInputs()) {
                found |= QString::fromLatin1(device.id().toBase64()) == m_deviceId;
            }
            if (!found) {
                fail("Audio input disconnected. Choose an input and start listening again.");
            }
        }
    });
    connect(&m_recognizer, &SpeechRecognizer::prepared, this, &ScriptureListener::capture);
    connect(&m_recognizer, &SpeechRecognizer::failed, this, &ScriptureListener::fail);
    connect(
        &m_recognizer, &SpeechRecognizer::transcript, this, [this](const QString &text, int ms) {
            if (!m_active) {
                return;
            }
            m_latency = ms;
            m_status = text.isEmpty() ? "Listening · No clear speech recognized"
                                      : "Listening for Scripture";
            acceptTranscript(text);
            if (ms > 2500) {
                m_status += " · Recognition is slow on this computer";
            }
            emit changed();
        });
    m_poll.setInterval(100);
    connect(&m_poll, &QTimer::timeout, this, [this] {
        emit levelChanged();
        if (!m_recognizer.busy()) {
            auto samples = m_audio.take();
            if (!samples.isEmpty()) {
                m_status = "Listening · Recognizing speech…";
                emit changed();
                m_recognizer.transcribe(std::move(samples));
            }
        }
    });
    connect(qApp, &QCoreApplication::aboutToQuit, this, &ScriptureListener::stop);
}

ScriptureListener::~ScriptureListener() {
    stop();
}

QVariantList ScriptureListener::devices() const {
    QVariantList result;
    for (const auto &device : QMediaDevices::audioInputs()) {
        result += QVariantMap { { "id", QString::fromLatin1(device.id().toBase64()) },
            { "name", device.description() } };
    }
    return result;
}

void ScriptureListener::setTranslation(const QString &id) {
    const auto translations = m_content->translations();
    QString chosen;
    for (const auto &row : translations) {
        if (row.toMap()["id"].toString() == id) {
            chosen = id;
        }
    }
    if (chosen.isEmpty() && !translations.isEmpty()) {
        chosen = translations.first().toMap()["id"].toString();
    }
    if (chosen == m_translation) {
        return;
    }
    m_translation = chosen;
    clear();
    emit changed();
}

void ScriptureListener::configureBibles(const QString &primary, const QString &secondary) {
    setTranslation(primary);
    QString second;
    for (const auto &row : m_content->translations()) {
        if (row.toMap()["id"].toString() == secondary && secondary != m_translation) {
            second = secondary;
        }
    }
    if (second != m_secondary) {
        m_secondary = second;
        clear();
        emit changed();
    }
}

void ScriptureListener::start(const QString &deviceId, const QString &language) {
    if (m_active || m_starting) {
        return;
    }
    if (!m_model.ready() || m_translation.isEmpty()) {
        fail("Download the speech model and select an installed Bible first.");
        return;
    }
    if (language != "auto" && language != "en" && language != "te") {
        fail("Choose Telugu, English, or automatic language detection.");
        return;
    }
    m_deviceId = deviceId;
    if (m_deviceId.isEmpty()) {
        m_deviceId = QString::fromLatin1(QMediaDevices::defaultAudioInput().id().toBase64());
    }
    m_starting = true;
    m_status = "Preparing local speech recognition…";
    const auto generation = ++m_generation;
    emit changed();
    auto prepare = [this, generation, language](const QPermission &permission) {
        if (generation != m_generation || !m_starting) {
            return;
        }
        if (permission.status() != Qt::PermissionStatus::Granted) {
            fail("Microphone access denied. Allow Selah in system microphone privacy settings.");
            return;
        }
        m_recognizer.prepare(SpeechModel::path(), language);
    };
    const QMicrophonePermission permission;
    if (qApp->checkPermission(permission) == Qt::PermissionStatus::Undetermined) {
        qApp->requestPermission(permission, this, prepare);
    } else if (qApp->checkPermission(permission) == Qt::PermissionStatus::Granted) {
        m_recognizer.prepare(SpeechModel::path(), language);
    } else {
        fail("Microphone access denied. Allow Selah in system microphone privacy settings.");
    }
}

void ScriptureListener::capture() {
    if (!m_starting) {
        return;
    }
    QAudioDevice chosen;
    for (const auto &device : QMediaDevices::audioInputs()) {
        if (QString::fromLatin1(device.id().toBase64()) == m_deviceId) {
            chosen = device;
        }
    }
    if (chosen.isNull()) {
        fail("No audio input available. Connect a microphone or mixer input.");
        return;
    }
    QAudioFormat format;
    format.setSampleRate(16000);
    format.setChannelCount(1);
    format.setSampleFormat(QAudioFormat::Int16);
    if (!chosen.isFormatSupported(format)) {
        format = chosen.preferredFormat();
    }
    m_audio.reset(format);
    m_source = std::make_unique<QAudioSource>(chosen, format);
    m_source->setBufferSize(format.bytesForDuration(200000));
    const auto generation = m_generation;
    connect(m_source.get(), &QAudioSource::stateChanged, this,
        [this, generation](QtAudio::State state) {
            if (state == QtAudio::StoppedState && m_source
                && m_source->error() != QtAudio::NoError) {
                // Defer destruction until QAudioSource has returned from its signal emission.
                QTimer::singleShot(0, this, [this, generation] {
                    if (generation == m_generation && (m_active || m_starting)) {
                        fail("Audio capture stopped. Check the input and microphone privacy "
                             "settings.");
                    }
                });
            }
        });
    m_input = m_source->start();
    if (!m_input) {
        fail("Could not open the audio input. Check device and microphone permissions.");
        return;
    }
    connect(m_input, &QIODevice::readyRead, this, [this] {
        while (m_input && m_input->bytesAvailable() > 0) {
            m_audio.append(m_input->read(64 * 1024));
        }
    });
    m_starting = false;
    m_active = true;
    m_status = "Listening · Waiting for speech";
    m_fragment.clear();
    m_poll.start();
    emit changed();
}

void ScriptureListener::stop() {
    ++m_generation;
    m_active = m_starting = false;
    m_poll.stop();
    if (m_source) {
        m_source->disconnect(this);
        if (m_input) {
            m_input->disconnect(this);
        }
        m_source->stop();
        m_source.reset();
        m_input = nullptr;
    }
    m_recognizer.stop();
    m_audio.reset({});
    m_fragment.clear();
    m_lastHeard.clear();
    m_status = "Listening is off";
    emit levelChanged();
    emit changed();
}

void ScriptureListener::fail(const QString &message) {
    stop();
    m_status = message;
    emit changed();
}

void ScriptureListener::clear() {
    m_suggestions.clear();
    m_recent.clear();
    m_fragment.clear();
    m_lastHeard.clear();
    m_preview->clearPreview();
    emit changed();
}

void ScriptureListener::dismiss(const QString &id) {
    for (int i = m_suggestions.size() - 1; i >= 0; --i) {
        if (m_suggestions[i].toMap()["id"].toString() == id) {
            m_suggestions.removeAt(i);
        }
    }
    emit changed();
}

void ScriptureListener::acceptTranscript(const QString &text) {
    if (text.trimmed().isEmpty()) {
        return;
    }
    m_lastHeard = text.left(1000);
    if (!m_fragmentAge.isValid() || m_fragmentAge.elapsed() > 12000) {
        m_fragment.clear();
    }
    m_fragmentAge.restart();
    m_fragment = SpokenReference::appendFragment(m_fragment, m_lastHeard);
    // Prefer the newest complete utterance over retained context from a previous reference.
    auto found = SpokenReference::extract(m_lastHeard, m_content->books(m_translation));
    if (found.isEmpty()) {
        found = SpokenReference::extract(m_fragment, m_content->books(m_translation));
    }
    m_status = found.isEmpty() ? "Listening · No complete reference heard"
                               : "Listening · Checking reference…";
    bool available = false;
    for (const auto &item : found) {
        auto candidate = item.toMap();
        const auto query = candidate["query"].toString();
        const auto verses = m_content->searchVerses(m_translation, query);
        if (verses.isEmpty()) {
            continue;
        }
        available = true;
        const auto now = m_clock.elapsed();
        if (m_recent.contains(query) && now - m_recent[query] < 30000) {
            continue;
        }
        m_recent[query] = now;
        candidate["id"] = QString::number(++m_id);
        candidate["translation"] = m_translation;
        candidate["secondary"] = m_secondary;
        candidate["reference"] = verses.first().toMap()["reference"];
        candidate["text"] = verses.first().toMap()["text"];
        m_suggestions.prepend(candidate);
        while (m_suggestions.size() > 5) {
            m_suggestions.removeLast();
        }
    }
    for (auto it = m_recent.begin(); it != m_recent.end();) {
        it = m_clock.elapsed() - it.value() > 30000 ? m_recent.erase(it) : std::next(it);
    }
    if (!found.isEmpty()) {
        m_fragment.clear();
        m_status = available ? "Listening · Scripture suggested below"
                             : "Reference unavailable in Scripture mode’s Bible";
    }
    emit changed();
}

bool ScriptureListener::previewSuggestion(const QString &id) {
    for (const auto &item : m_suggestions) {
        const auto candidate = item.toMap();
        if (candidate["id"].toString() == id) {
            auto verses = m_content->searchVerses(
                candidate["translation"].toString(), candidate["query"].toString());
            if (!candidate["secondary"].toString().isEmpty()) {
                const auto paired
                    = m_content->pairScripture(verses, candidate["secondary"].toString());
                if (!paired["error"].toString().isEmpty()) {
                    m_status = paired["error"].toString();
                    emit changed();
                    return false;
                }
                verses = paired["verses"].toList();
            }
            return !verses.isEmpty() && m_preview->previewScripture(verses, {});
        }
    }
    return false;
}

bool ScriptureListener::presentSuggestion(const QString &id, bool composition, int page) {
    return previewSuggestion(id) && m_preview->presentScripture(page, composition);
}
