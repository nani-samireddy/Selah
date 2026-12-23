#pragma once
#include <memory>
#include <QFutureWatcher>
#include <QObject>
#include <QVector>

// One resident model, one inference at a time, no unbounded work queue.
class SpeechRecognizer final : public QObject {
    Q_OBJECT
public:
    explicit SpeechRecognizer(QObject *parent = nullptr);
    ~SpeechRecognizer() override;
    void prepare(const QString &path, const QString &language);
    void transcribe(QVector<float> samples);
    void stop();

    bool busy() const { return m_busy; }

signals:
    void prepared();
    void transcript(const QString &text, int milliseconds);
    void failed(const QString &error);

private:
    struct Engine;

    struct Result {
        QString text, error;
        int milliseconds = 0;
        bool loading = false;
    };

    std::shared_ptr<Engine> m_engine;
    QFutureWatcher<Result> m_watcher;
    quint64 m_generation = 0, m_jobGeneration = 0;
    bool m_busy = false;
};
