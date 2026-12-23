#pragma once
#include "QuickAddController.h"
#include "SpeechAudioBuffer.h"
#include "SpeechModel.h"
#include "SpeechRecognizer.h"
#include <QAudioSource>
#include <QElapsedTimer>
#include <QMediaDevices>
#include <QTimer>
#include <QVariantList>

class ContentLibrary;
class QuickAddController;

class ScriptureListener final : public QObject {
    Q_OBJECT
    Q_PROPERTY(bool active READ active NOTIFY changed)
    Q_PROPERTY(bool starting READ starting NOTIFY changed)
    Q_PROPERTY(QString status READ status NOTIFY changed)
    Q_PROPERTY(QString lastHeard READ lastHeard NOTIFY changed)
    Q_PROPERTY(int latency READ latency NOTIFY changed)
    Q_PROPERTY(float level READ level NOTIFY levelChanged)
    Q_PROPERTY(QVariantList devices READ devices NOTIFY devicesChanged)
    Q_PROPERTY(QVariantList suggestions READ suggestions NOTIFY changed)
    Q_PROPERTY(QString translation READ translation WRITE setTranslation NOTIFY changed)
    Q_PROPERTY(QString secondaryTranslation READ secondaryTranslation NOTIFY changed)
    Q_PROPERTY(SpeechModel *model READ model CONSTANT)
    Q_PROPERTY(QuickAddController *preview READ preview CONSTANT)
public:
    ScriptureListener(
        ContentLibrary *content, QuickAddController *preview, QObject *parent = nullptr);
    ~ScriptureListener() override;

    bool active() const { return m_active; }

    bool starting() const { return m_starting; }

    QString status() const { return m_status; }

    QString lastHeard() const { return m_lastHeard; }

    int latency() const { return m_latency; }

    float level() const { return m_audio.level(); }

    QVariantList devices() const;

    QVariantList suggestions() const { return m_suggestions; }

    QString translation() const { return m_translation; }

    void setTranslation(const QString &id);

    QString secondaryTranslation() const { return m_secondary; }

    Q_INVOKABLE void configureBibles(const QString &primary, const QString &secondary);

    SpeechModel *model() { return &m_model; }

    QuickAddController *preview() const { return m_preview; }

    Q_INVOKABLE void start(const QString &deviceId, const QString &language);
    Q_INVOKABLE void stop();
    Q_INVOKABLE void dismiss(const QString &id);
    Q_INVOKABLE void clear();
    Q_INVOKABLE bool previewSuggestion(const QString &id);
    Q_INVOKABLE bool presentSuggestion(const QString &id, bool composition, int page = 0);
    // The same bounded parser entry point is used by the recognizer and deterministic tests.
    void acceptTranscript(const QString &text);
signals:
    void changed();
    void devicesChanged();
    void levelChanged();

private:
    void capture();
    void fail(const QString &message);
    ContentLibrary *m_content;
    QuickAddController *m_preview;
    SpeechModel m_model;
    SpeechRecognizer m_recognizer;
    QMediaDevices m_devices;
    std::unique_ptr<QAudioSource> m_source;
    QIODevice *m_input = nullptr;
    SpeechAudioBuffer m_audio;
    QTimer m_poll;
    QElapsedTimer m_fragmentAge, m_clock;
    QVariantList m_suggestions;
    QMap<QString, qint64> m_recent;
    QString m_translation, m_secondary, m_deviceId, m_status = "Listening is off", m_lastHeard,
                                                    m_fragment;
    bool m_active = false, m_starting = false;
    int m_latency = 0;
    quint64 m_generation = 0, m_id = 0;
};
