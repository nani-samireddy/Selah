#include "DocumentElements.h"
#include "OutputManager.h"
#include <QDebug>
#include <QImage>
#include <QTemporaryDir>

int runCompositionChecks() {
    QTemporaryDir folder;
    const auto path = folder.filePath("background.png");
    QImage image(48, 27, QImage::Format_RGB32);
    image.fill(Qt::blue);
    if (!image.save(path)) {
        return 1;
    }
    auto text = DocumentElements::text("Lyrics", "First lyric", 150, 250, 1620, 500, 90, "Arial");
    auto decoration = DocumentElements::text("Decoration", "", 0, 0, 1920, 1080, 36, "Arial");
    decoration["kind"] = "image";
    decoration["source"] = QUrl::fromLocalFile(path).toString();
    decoration["fit"] = "cover";
    QVariantMap first { { "name", "Verse" }, { "background", "#112233" }, { "ambientOpacity", 0.2 },
        { "notes", "Stage notes" }, { "elements", QVariantList { decoration, text } } };
    text["text"] = "Second lyric";
    QVariantMap second = first;
    second["name"] = "Chorus";
    second["background"] = "#ff0000";
    second["elements"] = QVariantList { text };
    const QVariantList slides { first, second };
    OutputManager output;
    output.takeLive(slides, 0);
    const auto snapshotId = output.snapshotId();
    output.setCompositionEnabled(true);
    const auto pinned = output.compositionBackground();
    if (pinned["elements"].toList().size() != 1 || output.audienceBackground() != "#112233") {
        return 2;
    }
    output.advance(1);
    if (output.compositionBackground() != pinned || output.liveSlides() != slides
        || output.snapshotId() != snapshotId || output.liveNotes() != "Stage notes"
        || output.audienceElements().size() != 2 || output.audienceBackground() != "#112233"
        || !output.transitioning()) {
        return 3;
    }
    const QVariantMap asset { { "name", "Blue" }, { "kind", "image" },
        { "source", QUrl::fromLocalFile(path).toString() } };
    if (!output.setCompositionBackground(asset)) {
        return 4;
    }
    const auto chosen = output.compositionBackground();
    output.setCompositionBackground(asset);
    if (output.compositionBackground() != chosen) {
        return 5; // Taking an already playing background must not change its decoder ID.
    }
    if (output.setCompositionBackground(
            { { "source", "https://example.com/video.mp4" }, { "kind", "video" } })
        || output.compositionBackground() != chosen) {
        return 6;
    }
    // A clear during the preceding cue's motion cuts directly to the latest
    // state; restoring after that cut starts a fresh lyric animation.
    output.clearText(true);
    if (!output.textCleared() || output.compositionBackground() != chosen) {
        return 7;
    }
    output.clearText(false);
    if (!output.transitioning() || output.textCleared()) {
        return 7;
    }
    output.blackout("audience", true);
    if (output.transitioning() || !output.audienceBlack()) {
        return 8;
    }
    output.setCompositionMotion("push-up");
    output.setCompositionDuration(800);
    output.setCompositionTextPreset("backing");
    const auto textStyle = output.compositionTextStyle();
    output.setCompositionTextPreset("invalid");
    if (output.compositionTextPreset() != "backing" || textStyle["readabilityColor"] != "#FFFFFF"
        || textStyle["readabilityBacking"] != "#B3000000"
        || output.compositionBackground() != chosen || output.liveSlides() != slides
        || output.snapshotId() != snapshotId) {
        return 12;
    }
    const auto session = output.sessionSnapshot();
    OutputManager restored;
    if (!restored.restoreSession(session) || !restored.compositionEnabled()
        || restored.compositionBackground() != chosen || restored.compositionMotion() != "push-up"
        || restored.compositionDuration() != 800 || restored.audienceEnabled()
        || restored.compositionTextPreset() != "backing" || restored.playing()) {
        return 9;
    }
    auto invalid = session;
    invalid["compositionMotion"] = "unknown";
    if (restored.restoreSession(invalid) || restored.compositionMotion() != "push-up") {
        return 10;
    }
    invalid = session;
    invalid["compositionTextPreset"] = "invalid";
    if (restored.restoreSession(invalid) || restored.compositionTextPreset() != "backing") {
        return 13;
    }
    auto legacy = session;
    legacy.remove("compositionTextPreset");
    if (!restored.restoreSession(legacy) || !restored.compositionTextStyle().isEmpty()) {
        return 14;
    }
    auto customStyle = textStyle;
    customStyle["readabilityColor"] = "#ffffcc";
    customStyle["readabilityOutlineWidth"] = 5.0;
    const QVariantMap layerAttrs { { "x", 120.0 }, { "y", 240.0 }, { "width", 1600.0 },
        { "height", 500.0 }, { "alignment", "center" }, { "verticalAlignment", "center" } };
    customStyle["layerStyles"] = QVariantList { QVariantMap { { "binding", "Scripture text" },
        { "occurrence", 0 }, { "index", 0 }, { "name", "Verse" }, { "attributes", layerAttrs },
        { "style", textStyle } } };
    const auto customId = output.saveTextPreset("Test appearance", customStyle);
    if (customId.isEmpty() || !output.saveTextPreset("Invalid", {}, "white").isEmpty()) {
        return 15;
    }
    output.setCompositionTextPreset(customId);
    const auto customSession = output.sessionSnapshot();
    OutputManager libraryReload;
    libraryReload.setCompositionTextPreset(customId);
    if (libraryReload.compositionTextPreset() != customId
        || libraryReload.compositionTextStyle()["readabilityOutlineWidth"].toDouble() != 5.0) {
        return 16;
    }
    if (libraryReload.compositionTextStyle()["layerStyles"]
            .toList()
            .value(0)
            .toMap()["attributes"]
            .toMap()
        != layerAttrs) {
        return 21;
    }
    auto badLayers = customStyle;
    auto badAttrs = layerAttrs;
    badAttrs["x"] = 1900.0;
    auto badLayer = customStyle["layerStyles"].toList().value(0).toMap();
    badLayer["attributes"] = badAttrs;
    badLayers["layerStyles"] = QVariantList { badLayer };
    if (!output.saveTextPreset("Off canvas", badLayers).isEmpty()) {
        return 22;
    }
    const auto copyId = output.saveTextPreset("Copy", customStyle);
    if (copyId.isEmpty() || copyId == customId
        || output.saveTextPreset("Renamed", customStyle, customId) != customId) {
        return 17;
    }
    if (output.deleteTextPreset("white") || !output.deleteTextPreset(customId)
        || output.compositionTextPreset() != "original" || !output.deleteTextPreset(copyId)) {
        return 18;
    }
    if (!restored.restoreSession(customSession)
        || restored.compositionTextStyle()["readabilityOutlineWidth"].toDouble() != 5.0
        || restored.audienceEnabled()) {
        return 19;
    }
    invalid = customSession;
    customStyle["readabilityDim"] = 2.0;
    invalid["compositionTextStyle"] = customStyle;
    if (restored.restoreSession(invalid)
        || !output.saveTextPreset("Invalid dim", customStyle).isEmpty()) {
        return 20;
    }
    output.setCompositionEnabled(false);
    if (output.audienceBackground() != "#ff0000" || output.liveSlides() != slides) {
        return 11;
    }
    qInfo() << "Composition checks passed: independent backgrounds, stable cue IDs, lyric motion, "
               "clear/blackout, unchanged program and safe recovery.";
    return 0;
}
