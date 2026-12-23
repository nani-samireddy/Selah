#pragma once
#include <QAudioFormat>
#include <QByteArray>
#include <QVector>

// Bounded mono 16 kHz rolling audio. Silence does not enqueue recognition work.
class SpeechAudioBuffer {
public:
    void reset(const QAudioFormat &format);
    void append(const QByteArray &pcm);
    QVector<float> take();

    float level() const { return m_level; }

    qsizetype bufferedSamples() const { return m_audio.size(); }

private:
    void sample(float value);
    QAudioFormat m_format;
    QByteArray m_partial;
    QVector<float> m_audio;
    double m_phase = 0;
    float m_previous = 0, m_energy = 0, m_level = 0;
    int m_frameSamples = 0;
    qint64 m_count = 0, m_lastVoice = 0, m_dispatchedVoice = 0, m_dispatch = 0;
    qint64 m_phraseStart = -1, m_phraseVoice = 0;
};
