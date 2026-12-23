#include "SpeechModel.h"
#include <QStandardPaths>

namespace {
const QByteArray sha = "394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2";
}

QString SpeechModel::path() {
    return QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)
        + "/speech/ggml-large-v3-turbo-q5_0.bin";
}

SpeechModel::SpeechModel(QObject *parent)
    : QObject(parent) {
    // Verify once, before the operator starts listening; never hash on the audio thread.
    m_ready = VerifiedDownload::matches(path(), sha);
    m_status = m_ready ? "Local Telugu / English speech model ready"
                       : "Download the multilingual speech model · 575 MB";
    connect(&m_download, &VerifiedDownload::progress, this, [this](qint64 n, qint64 total) {
        m_progress = total > 0 ? double(n) / total : 0;
        emit changed();
    });
    connect(&m_download, &VerifiedDownload::finished, this,
        [this](const QString &, const QString &error) {
            m_ready = error.isEmpty();
            m_status = m_ready ? "Speech model verified. Use Listen when ready." : error;
            emit changed();
        });
}

void SpeechModel::install() {
    if (busy() || m_ready) {
        return;
    }
    m_progress = 0;
    m_status = "Downloading local speech model…";
    m_download.start(QUrl("https://huggingface.co/ggerganov/whisper.cpp/resolve/"
                          "5359861c739e955e79d9a303bcbc70fb988958b1/ggml-large-v3-turbo-q5_0.bin"),
        path(), sha, 600 * 1024 * 1024);
    emit changed();
}

void SpeechModel::cancel() {
    m_download.cancel();
}
