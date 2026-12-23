#include "EditorDocument.h"
#include "OutputManager.h"
#include "ProgramSlides.h"
#include "SlideTransition.h"
#include <QUuid>

QVariantMap OutputManager::sessionSnapshot() const {
    return { { "slides", m_liveSlides }, { "index", m_index }, { "source", m_liveSource },
        { "resumeIndex", m_resumeIndex }, { "message", m_stageMessage },
        { "remaining", m_remaining }, { "musician", m_musicianView },
        { "cueOverlay", m_cueOverlay }, { "cueTransition", m_cueTransition },
        { "compositionEnabled", m_compositionEnabled },
        { "compositionBackground", m_compositionBackground },
        { "compositionMotion", m_compositionMotion },
        { "compositionTextPreset", m_compositionTextPreset },
        { "compositionTextStyle", compositionTextStyle() },
        { "compositionDuration", m_compositionDuration } };
}

bool OutputManager::restoreSession(const QVariantMap &snapshot) {
    const auto slides = snapshot["slides"].toList();
    const int index = snapshot.value("index", -1).toInt(),
              resume = snapshot.value("resumeIndex", -1).toInt();
    if (slides.isEmpty() || slides.size() > 5000 || index < 0 || index >= slides.size()
        || resume < -1 || resume >= slides.size() || snapshot["message"].toString().size() > 10000
        || snapshot["source"].toString().size() > 1000) {
        return false;
    }
    const auto overlay = snapshot["cueOverlay"].toMap();
    const auto transition = snapshot["cueTransition"].toMap();
    const auto background = snapshot["compositionBackground"].toMap();
    const auto motion = snapshot.value("compositionMotion", "fade").toString();
    const auto textPreset = snapshot.value("compositionTextPreset", "original").toString();
    const bool customText
        = textPreset.startsWith("custom-text-") && !QUuid(textPreset.mid(12)).isNull();
    const auto textStyle = customText ? validatedTextStyle(snapshot["compositionTextStyle"].toMap())
                                      : QVariantMap {};
    const int duration = snapshot.value("compositionDuration", 450).toInt();
    if (!QStringList { "cut", "fade", "push-up", "zoom-in" }.contains(motion) || duration < 150
        || duration > 1500
        || (customText
                ? textStyle.isEmpty()
                : !QStringList { "original", "white", "dark", "outline", "backing", "dimmed" }
                      .contains(textPreset))) {
        return false;
    }
    if (!background.isEmpty()) {
        if (EditorDocument::validatedSlides({ background }).isEmpty()) {
            return false;
        }
        for (const auto &value : background.value("elements").toList()) {
            const auto layer = value.toMap();
            if ((layer["kind"] != "image" && layer["kind"] != "video")
                || !layer.value("muted", false).toBool()) {
                return false;
            }
        }
    }
    if (!transition.isEmpty() && !SlideTransition::valid(transition)) {
        return false;
    }
    if (!overlay.isEmpty()
        && EditorDocument::validatedSlides({ QVariantMap { { "background", "#000000" },
                                               { "elements", QVariantList { overlay } } } })
            .isEmpty()) {
        return false;
    }
    QVariantList validated;
    for (int i = 0; i < slides.size(); i += 500) {
        const auto chunk
            = EditorDocument::validatedSlides(ProgramSlides::cloneWithFreshIds(slides.mid(i, 500)));
        if (chunk.isEmpty()) {
            return false;
        }
        validated += chunk;
    }
    stop("audience");
    stop("stage");
    finishTransition();
    m_liveSlides = validated;
    m_cueOverlay = overlay;
    m_cueTransition = transition;
    m_compositionEnabled = snapshot["compositionEnabled"].toBool();
    m_compositionBackground = background;
    m_compositionMotion = motion;
    m_compositionTextPreset = textPreset;
    m_activeTextStyle = textStyle;
    m_compositionDuration = duration;
    m_index = index;
    m_resumeIndex = resume;
    m_liveSource = snapshot["source"].toString();
    m_stageMessage = snapshot["message"].toString();
    m_remaining = qBound(0, snapshot["remaining"].toInt(), 180 * 60);
    m_musicianView = snapshot["musician"].toBool();
    m_playing = false;
    m_audioEnabled = false;
    m_timer.stop();
    m_defaultImageLive.clear();
    m_textCleared = false;
    m_audienceBlack = false;
    m_stageBlack = false;
    m_snapshotId = QUuid::createUuid().toString(QUuid::WithoutBraces);
    m_status = "Session recovered · outputs off";
    emit snapshotChanged();
    emit liveChanged();
    emit stateChanged();
    return true;
}
