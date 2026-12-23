#pragma once
#include "VerifiedDownload.h"

class SpeechModel final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool ready READ ready NOTIFY changed)
    Q_PROPERTY(bool busy READ busy NOTIFY changed)
    Q_PROPERTY(QString status READ status NOTIFY changed)
    Q_PROPERTY(double progress READ progress NOTIFY changed)
public:
    explicit SpeechModel(QObject *parent = nullptr);

    bool ready() const { return m_ready; }

    bool busy() const { return m_download.busy(); }

    QString status() const { return m_status; }

    double progress() const { return m_progress; }

    static QString path();
    Q_INVOKABLE void install();
    Q_INVOKABLE void cancel();
signals:
    void changed();

private:
    VerifiedDownload m_download;
    bool m_ready = false;
    QString m_status;
    double m_progress = 0;
};
