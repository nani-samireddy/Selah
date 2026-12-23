#include "SpeechAudioBuffer.h"
#include <cmath>

void SpeechAudioBuffer::reset(const QAudioFormat &format) {
    *this = SpeechAudioBuffer();
    m_format = format;
}

void SpeechAudioBuffer::append(const QByteArray &pcm) {
    if (!m_format.isValid() || m_format.channelCount() > 32 || m_format.sampleRate() < 8000) {
        return;
    }
    m_partial += pcm;
    const int stride = m_format.bytesPerFrame();
    const int bytes = m_format.bytesPerSample();
    const int frames = m_partial.size() / stride;
    for (int i = 0; i < frames; ++i) {
        float value = 0;
        for (int ch = 0; ch < m_format.channelCount(); ++ch) {
            value
                += m_format.normalizedSampleValue(m_partial.constData() + i * stride + ch * bytes);
        }
        value /= m_format.channelCount();
        if (!std::isfinite(value)) {
            value = 0;
        }
        // Linear interpolation preserves phase across arbitrary device read boundaries.
        const double step = 16000.0 / m_format.sampleRate();
        m_phase += step;
        while (m_phase >= 1.0) {
            const float fraction = float(1.0 - (m_phase - 1.0) / step);
            sample(m_previous + qBound(0.0f, fraction, 1.0f) * (value - m_previous));
            m_phase -= 1.0;
        }
        m_previous = value;
    }
    m_partial.remove(0, frames * stride);
    if (m_audio.size() > 8 * 16000) {
        m_audio.remove(0, m_audio.size() - 8 * 16000);
    }
}

void SpeechAudioBuffer::sample(float value) {
    m_audio += qBound(-1.0f, value, 1.0f);
    ++m_count;
    m_energy += value * value;
    if (++m_frameSamples >= 320) {
        m_level = std::sqrt(m_energy / m_frameSamples);
        if (m_level >= 0.004f) {
            if (m_phraseStart < 0 || m_count - m_lastVoice > 12800) {
                m_phraseStart = m_count - m_frameSamples;
                m_phraseVoice = 0;
                m_dispatch = m_phraseStart;
            }
            m_lastVoice = m_count;
            m_phraseVoice += m_frameSamples;
        }
        m_energy = 0;
        m_frameSamples = 0;
    }
}

QVector<float> SpeechAudioBuffer::take() {
    if (m_lastVoice <= m_dispatchedVoice || m_phraseVoice < 2560
        || (m_count - m_lastVoice < 5120 && m_count - m_dispatch < 40000)) {
        return {};
    }
    m_dispatchedVoice = m_lastVoice;
    m_dispatch = m_count;
    const auto bufferStart = m_count - m_audio.size();
    if (m_lastVoice <= bufferStart) {
        // A stalled recognizer must drop expired audio, never slice before the buffer.
        return {};
    }
    const auto start = qMax(bufferStart, qMax(m_phraseStart - 1600, m_count - 6 * 16000));
    const auto end = qMin(m_count, m_lastVoice + 3200);
    auto result = m_audio.sliced(start - bufferStart, end - start);
    // Keep quiet microphone speech within the decoder's useful range, without clipping.
    float peak = 0;
    for (const auto value : result) {
        peak = qMax(peak, std::abs(value));
    }
    const float gain = peak > 0 ? qMin(4.0f, 0.7f / peak) : 1.0f;
    for (auto &value : result) {
        value *= gain;
    }
    if (result.size() < 16000) {
        result.resize(16000);
    }
    return result;
}
