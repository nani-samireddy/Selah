#include "ContentLibrary.h"
#include "OutputManager.h"
#include "QuickAddController.h"
#include "ScriptureListener.h"
#include "SpeechAudioBuffer.h"
#include "SpeechRecognizer.h"
#include "SpokenReference.h"
#include <algorithm>
#include <cmath>
#include <QDebug>
#include <QEventLoop>
#include <QFile>
#include <QTemporaryDir>

int runSpeechChecks() {
    QTemporaryDir folder;
    ContentLibrary content(nullptr, folder.path());
    const auto books = content.books("engwebp");
    for (const auto &parts : QList<QStringList> { { "John", "chapter three", "verse sixteen" },
             { "యోహాను", "మూడవ అధ్యాయం", "పదహారవ వచనం" },
             { "yohanu", "adhyayam mudu", "vachanam padaharu" } }) {
        QList<int> order { 0, 1, 2 };
        do {
            const auto input = parts[order[0]] + " " + parts[order[1]] + " " + parts[order[2]];
            const auto found = SpokenReference::extract(input, books);
            if (found.size() != 1 || found.first().toMap()["query"] != "JHN 3:16"
                || found.first().toMap()["ambiguous"].toBool()) {
                qCritical() << "Spoken permutation failed" << input << found;
                return 14;
            }
        } while (std::next_permutation(order.begin(), order.end()));
    }
    const QStringList permutations { "John chapter three verse sixteen",
        "John verse sixteen chapter three", "chapter three John verse sixteen",
        "chapter three verse sixteen John", "verse sixteen John chapter three",
        "verse sixteen chapter three John", "John third chapter sixteenth verse",
        "sixteenth verse third chapter John", "John 3:16", "3:16 John", "John three verse sixteen",
        "యోహాను మూడవ అధ్యాయం పదహారవ వచనం", "పదహారవ వచనం యోహాను మూడవ అధ్యాయం", "మూడవ అధ్యాయం పదహారవ వచనం యోహాను",
        "యోహాను అధ్యాయం మూడు వచనం పదహారు", "verse sixteen యోహాను chapter three",
        "ఆదికాండము అధ్యాయం ఒకటి వచనం ఒకటి" };
    for (const auto &input : permutations) {
        const auto result = SpokenReference::extract(input, books);
        const auto expected = input.startsWith("ఆదికాండము") ? "GEN 1:1" : "JHN 3:16";
        if (result.size() != 1 || result.first().toMap()["query"] != expected
            || result.first().toMap()["ambiguous"].toBool()) {
            qCritical() << "Spoken reference order failed" << input << result;
            return 1;
        }
    }
    for (const auto &input : { "John chapter zero verse sixteen", "John chapter three",
             "John verse sixteen", "we have three choices and sixteen people like John",
             "John chapter three chapter four verse sixteen", "music and applause" }) {
        if (!SpokenReference::extract(input, books).isEmpty()) {
            qCritical() << "Should not suggest" << input;
            return 2;
        }
    }
    const auto ambiguous = SpokenReference::extract("sixteen three John", books);
    if (ambiguous.size() != 2 || !ambiguous.first().toMap()["ambiguous"].toBool()) {
        return 3;
    }
    for (const auto &input :
        { "keerthanalu mudu aaru", "keertanalu moodu aaru", "కీర్తనలు మూడు ఆరు", "కిర్తనలు మోడు 6",
            "கீர்த்தனலு மூடு ஆரு", "కిర్తనలు మోడు 6 కిర్తనలు మోడు 6 కిర్తనలు మోడు 6 కిర్తనలు" }) {
        const auto found = SpokenReference::extract(input, books);
        if (found.size() != 1 || found.first().toMap()["query"] != "PSA 3:6") {
            qCritical() << "Telugu Psalms failed" << input << found;
            return 13;
        }
    }
    if (SpokenReference::extract("first John chapter three verse sixteen", books)
                .value(0)
                .toMap()["query"]
            != "1JN 3:16"
        || SpokenReference::normalize("Psalm one hundred and nineteen verse one hundred five")
            != "psalm 119 verse 105") {
        return 4;
    }
    const auto fragment
        = SpokenReference::appendFragment("verse sixteen chapter", "chapter three John");
    if (fragment != "verse sixteen chapter three John"
        || SpokenReference::extract(fragment, books).value(0).toMap()["query"] != "JHN 3:16") {
        return 5;
    }

    // Selection, recognition, and stop do not alter output. Present is the only mutation.
    OutputManager outputs;
    QuickAddController preview(&content, nullptr, nullptr, &outputs, nullptr, false);
    ScriptureListener listener(&content, &preview);
    listener.configureBibles("engwebp", "");
    listener.acceptTranscript("verse sixteen");
    listener.acceptTranscript("chapter three");
    listener.acceptTranscript("John");
    if (listener.suggestions().size() != 1 || outputs.liveCount() != 0) {
        return 6;
    }
    const auto id = listener.suggestions().first().toMap()["id"].toString();
    listener.acceptTranscript("John three sixteen");
    if (listener.suggestions().size() != 1 || !listener.previewSuggestion(id)
        || preview.slides().isEmpty() || outputs.liveCount() != 0) {
        return 7;
    }
    listener.stop();
    if (listener.active() || outputs.liveCount() != 0 || !listener.lastHeard().isEmpty()
        || !listener.presentSuggestion(id, true) || outputs.liveCount() == 0
        || outputs.audienceEnabled()) {
        return 8;
    }
    const auto size = outputs.liveCount();
    listener.dismiss(id);
    if (listener.presentSuggestion(id, false) || outputs.liveCount() != size) {
        return 9;
    }
    listener.acceptTranscript("John chapter one verse nine hundred");
    if (!listener.suggestions().isEmpty()) {
        return 10;
    }
    listener.configureBibles("tel2017", "engwebp");
    listener.acceptTranscript("keerthanalu mudu aaru");
    const auto pairedId = listener.suggestions().value(0).toMap()["id"].toString();
    if (listener.translation() != "tel2017" || listener.secondaryTranslation() != "engwebp"
        || !listener.previewSuggestion(pairedId)
        || preview.slides().value(0).toMap()["sourceLocation"].toMap()["translation"] != "tel2017"
        || preview.slides().value(0).toMap()["sourceSecondary"].toMap()["translation"] != "engwebp"
        || outputs.liveCount() != size) {
        qCritical() << "Shared dual-Bible settings failed" << preview.slides().value(0);
        return 15;
    }
    listener.configureBibles("engwebp", "");
    if (!listener.suggestions().isEmpty() || !listener.secondaryTranslation().isEmpty()) {
        return 16;
    }

    // Fragmented stereo 48k input must become bounded 16k mono with no queue during silence.
    QAudioFormat format;
    format.setSampleRate(48000);
    format.setChannelCount(2);
    format.setSampleFormat(QAudioFormat::Int16);
    SpeechAudioBuffer buffer;
    buffer.reset(format);
    QByteArray pcm;
    for (int i = 0; i < 48000 * 2; ++i) {
        const qint16 sample = i < 48000 ? qint16(std::sin(i * 0.05) * 6000) : 0;
        pcm.append(reinterpret_cast<const char *>(&sample), 2);
        pcm.append(reinterpret_cast<const char *>(&sample), 2);
    }
    for (int i = 0; i < pcm.size(); i += 997) {
        buffer.append(pcm.mid(i, 997));
    }
    const auto audio = buffer.take();
    if (qAbs(buffer.bufferedSamples() - 32000) > 1 || audio.size() < 16000 || audio.size() > 24000
        || !buffer.take().isEmpty()) {
        qCritical() << "Resampling failed" << audio.size();
        return 11;
    }
    const QByteArray silence(48000 * 4, '\0');
    for (int i = 0; i < 30; ++i) {
        buffer.append(silence);
    }
    if (buffer.bufferedSamples() > 8 * 16000 || !buffer.take().isEmpty()) {
        return 12;
    }
    QAudioFormat mono;
    mono.setSampleRate(16000);
    mono.setChannelCount(1);
    mono.setSampleFormat(QAudioFormat::Int16);
    buffer.reset(mono);
    buffer.append(QByteArray(10 * 16000 * 2, '\0'));
    const auto pulse = QByteArray("\x00\x10\x00\xf0", 4).repeated(160);
    buffer.append(pulse); // First 20 ms after a long idle period.
    if (!buffer.take().isEmpty()) {
        qCritical() << "Idle time must not trigger recognition of only 20 ms of speech";
        return 17;
    }
    for (int i = 0; i < 50; ++i) {
        buffer.append(pulse);
    }
    buffer.append(QByteArray(6400 * 2, '\0'));
    const auto shortSpeech = buffer.take();
    if (shortSpeech.size() < 16000 || shortSpeech.size() > 2 * 16000) {
        qCritical() << "Idle silence must be trimmed before decoding" << shortSpeech.size();
        return 18;
    }
    buffer.append(pulse.repeated(25));
    buffer.append(QByteArray(10 * 16000 * 2, '\0'));
    if (!buffer.take().isEmpty()) {
        qCritical() << "Expired speech must be dropped after a stalled decoder";
        return 19;
    }
    qInfo() << "Spoken Scripture matching, staging and audio buffer checks passed";
    return 0;
}

// Optional real-engine check: a mono 16k signed-16 WAV, decoded entirely offline.
int runSpeechAudioCheck(
    const QString &model, const QString &wav, const QString &language, const QString &expected) {
    QFile file(wav);
    if (!file.open(QIODevice::ReadOnly)) {
        return 1;
    }
    const auto bytes = file.readAll();
    const int offset = bytes.indexOf("data");
    if (offset < 0) {
        return 2;
    }
    QAudioFormat format;
    format.setSampleRate(16000);
    format.setChannelCount(1);
    format.setSampleFormat(QAudioFormat::Int16);
    SpeechAudioBuffer buffer;
    buffer.reset(format);
    buffer.append(bytes.mid(offset + 8));
    auto audio = buffer.take();
    SpeechRecognizer recognizer;
    QEventLoop loop;
    int result = 3;
    QObject::connect(
        &recognizer, &SpeechRecognizer::prepared, &loop, [&] { recognizer.transcribe(audio); });
    QObject::connect(&recognizer, &SpeechRecognizer::failed, &loop, [&](const QString &error) {
        qCritical() << error;
        loop.quit();
    });
    QObject::connect(
        &recognizer, &SpeechRecognizer::transcript, &loop, [&](const QString &text, int ms) {
            qInfo() << "Speech engine:" << ms << "ms; heard:" << text;
            const auto found = SpokenReference::extract(text, {});
            qInfo() << "Detected:" << found;
            for (const auto &item : found) {
                if (item.toMap()["query"] == expected) {
                    result = 0;
                }
            }
            loop.quit();
        });
    QTimer::singleShot(60000, &loop, &QEventLoop::quit);
    recognizer.prepare(model, language);
    loop.exec();
    return result;
}
