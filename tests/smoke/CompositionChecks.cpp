#include "CompositionChecks.h"
#include "DocumentElements.h"
#include "MediaLibrary.h"
#include "NdiController.h"
#include "OutputManager.h"
#include "ScriptureListener.h"
#include "VisualLookup.h"
#include <memory>
#include <QDir>
#include <QGuiApplication>
#include <QImage>
#include <QJSValue>
#include <QMouseEvent>
#include <QQmlApplicationEngine>
#include <QQuickImageProvider>
#include <QQuickWindow>
#include <QSet>
#include <QTimer>

void runCompositionOutputChecks(OutputManager &outputs, QQmlApplicationEngine &engine,
    const QString &video, const QString &folder) {
    QDir().mkpath(folder);
    auto root = qobject_cast<QQuickWindow *>(engine.rootObjects().value(0));
    if (!root) {
        qApp->exit(961);
        return;
    }
    root->resize(1280, 900);
    auto sender = qobject_cast<NdiController *>(root->property("ndi").value<QObject *>());
    QMetaObject::invokeMethod(root, "switchWorkspace", Q_ARG(QVariant, QVariant("present")));
    auto text = DocumentElements::text(
        "Lyrics", "We gather in Your light", 150, 350, 1620, 400, 110, "Public Sans");
    text["alignment"] = "center";
    text["verticalAlignment"] = "center";
    text["color"] = "#FFFFFF";
    QVariantMap first { { "name", "Verse 1" }, { "background", "#221133" },
        { "programItemId", "demo-song" }, { "programItemTitle", "Living hope" },
        { "elements", QVariantList { text } } };
    auto second = first;
    text["text"] = "Your love will guide our way";
    second["name"] = "Chorus";
    second["elements"] = QVariantList { text };
    auto interlude = first;
    interlude["name"] = "Media interlude";
    interlude["background"] = "#186040";
    interlude["elements"] = QVariantList {};
    outputs.takeLive({ first, second, interlude }, 0, "composition-smoke");
    const QVariantMap videoAsset { { "kind", "video" }, { "name", "Motion background" },
        { "source", QUrl::fromLocalFile(video).toString() } };
    auto library = qobject_cast<MediaLibrary *>(root->property("library").value<QObject *>());
    if (library) {
        library->registerAsset(videoAsset);
        library->setTags(videoAsset["source"].toString(),
            QStringList { "Smoke backgrounds", "Smoke secondary" });
        QImage untagged(64, 64, QImage::Format_RGB32);
        untagged.fill(QColor("#19382C"));
        const auto path = folder + "/untagged-background.png";
        untagged.save(path);
        library->registerAsset({ { "kind", "image" }, { "name", "Untagged test background" },
            { "source", QUrl::fromLocalFile(path).toString() }, { "tags", QStringList {} } });
    }
    QMetaObject::invokeMethod(VisualLookup::find(root->contentItem(), "presentationModeSelector"),
        "chosen", Q_ARG(QString, "composition"));
    outputs.setCompositionEnabled(true);
    outputs.setCompositionMotion("fade");
    outputs.setCompositionDuration(1500);
    if (!outputs.setCompositionBackground(videoAsset)) {
        qCritical() << outputs.status();
        qApp->exit(962);
        return;
    }
    outputs.preview("audience");
    const auto snapshot = outputs.snapshotId();

    struct State {
        int ticks = 0;
        int phase = 0;
        QVariantMap before;
        QVariantList scriptureSelection;
        bool tagGroupsChecked = false;
    };

    auto state = std::make_shared<State>();
    auto timer = new QTimer(&engine);
    timer->setInterval(200);
    QObject::connect(
        timer, &QTimer::timeout, &engine, [&, root, sender, state, timer, snapshot, folder, video] {
            auto fail = [timer](const QString &message) {
                qCritical() << "Composition smoke failed:" << message;
                timer->stop();
                qApp->exit(963);
            };
            if (++state->ticks > 125) {
                fail("Timed out waiting for background video");
                return;
            }
            QQuickWindow *audience = nullptr;
            for (auto window : QGuiApplication::topLevelWindows()) {
                if (window->title().contains("Audience output")) {
                    audience = qobject_cast<QQuickWindow *>(window);
                }
            }
            auto renderer = audience
                ? VisualLookup::find(audience->contentItem(), "physicalAudienceRenderer")
                : nullptr;
            if (!renderer && state->phase < 25) {
                fail("Audience renderer is unavailable");
                return;
            }
            auto wrapped = engine.newQObject(renderer);
            const auto layers = renderer
                ? wrapped.property("probe").callWithInstance(wrapped).toVariant().toList()
                : QVariantList {};
            QVariantMap background;
            for (const auto &value : layers) {
                if (value.toMap()["kind"] == "video") {
                    background = value.toMap();
                }
            }
            if (state->phase == 0) {
                if (background["frames"].toInt() < 3) {
                    return;
                }
                auto bank = VisualLookup::find(root->contentItem(), "compositionBackgroundGrid");
                auto filter = VisualLookup::find(root->contentItem(), "backgroundTagFilter");
                if (!bank || !filter) {
                    fail("Tagged background bank is unavailable");
                    return;
                }
                const auto groups = engine.newQObject(bank).property("groups").toVariant().toList();
                if (!state->tagGroupsChecked) {
                    QSet<QString> matched;
                    for (const auto &value : groups) {
                        const auto group = value.toMap();
                        const auto id = group["id"].toString();
                        for (const auto &asset : group["assets"].toList()) {
                            if (asset.toMap()["source"] == QUrl::fromLocalFile(video).toString()
                                || (id == "untagged"
                                    && asset.toMap()["name"] == "Untagged test background")) {
                                matched.insert(id);
                            }
                        }
                    }
                    if (!matched.contains("tag:smoke backgrounds")
                        || !matched.contains("tag:smoke secondary")
                        || !matched.contains("untagged")) {
                        fail("Media must appear in each matching tag group and retain untagged "
                             "items");
                        return;
                    }
                    root->grabWindow().save(folder + "/backgrounds-by-tag.png");
                    filter->setProperty("selection", "tag:Smoke backgrounds");
                    state->tagGroupsChecked = true;
                    return;
                }
                auto group = VisualLookup::find(
                    root->contentItem(), "compositionBackgroundGroup_tag:smoke backgrounds");
                auto toggle = VisualLookup::find(
                    root->contentItem(), "compositionBackgroundToggle_tag:smoke backgrounds");
                const auto beforeBackground = outputs.compositionBackground();
                if (groups.size() != 1 || !group || !toggle
                    || !QMetaObject::invokeMethod(toggle, "clicked")
                    || group->property("opened").toBool()
                    || !QMetaObject::invokeMethod(toggle, "clicked")
                    || !group->property("opened").toBool()
                    || outputs.compositionBackground() != beforeBackground
                    || outputs.snapshotId() != snapshot || outputs.liveIndex() != 0) {
                    fail("Tag filtering and collapsing must preserve the live background and cue");
                    return;
                }
                if (!VisualLookup::find(root->contentItem(), "compositionLyric_0")
                    || !VisualLookup::find(root->contentItem(), "compositionBackgroundGrid")) {
                    fail("Composition banks did not load");
                    return;
                }
                auto cue = VisualLookup::find(root->contentItem(), "compositionLyric_0");
                auto preview = VisualLookup::find(cue, "cueSlidePreview");
                auto toolbar = VisualLookup::find(root->contentItem(), "compositionTextToolbar");
                if (!preview || !preview->property("textOnly").toBool()
                    || !preview->property("transparentBackground").toBool() || !toolbar
                    || toolbar->mapToItem(root->contentItem(), QPointF()).x()
                        <= VisualLookup::find(root->contentItem(), "mainOutputMonitor")
                                ->mapToItem(root->contentItem(), QPointF())
                                .x()
                            + 100) {
                    fail("Layer styles must sit with lyric cues, whose previews contain text only");
                    return;
                }
                root->grabWindow().save(folder + "/composition.png");
                audience->grabWindow().save(folder + "/first-lyric.png");
                state->before = background;
                auto chorus = VisualLookup::find(root->contentItem(), "compositionLyric_1");
                if (!chorus || !QMetaObject::invokeMethod(chorus, "clicked")
                    || outputs.liveIndex() != 1) {
                    fail("Clicking a lyric cue did not take it live");
                    return;
                }
                state->phase = 1;
            } else if (state->phase == 1) {
                // A window grab can deliver a queued test tick before the 16 ms
                // transition timer. Wait for a rendered frame rather than treating
                // progress zero as a failed animation.
                if (outputs.transitioning() && outputs.transitionProgress() == 0) {
                    return;
                }
                if (background["token"] != state->before["token"]) {
                    fail("Lyric cue restarted the background decoder");
                    return;
                }
                if (!outputs.transitioning() || outputs.transitionProgress() <= 0
                    || outputs.transitionProgress() >= 1) {
                    fail("Lyric motion is not running");
                    return;
                }
                audience->grabWindow().save(folder + "/lyric-midpoint.png");
                state->phase = 2;
            } else if (state->phase == 2 && !outputs.transitioning()) {
                audience->grabWindow().save(folder + "/second-lyric.png");
                outputs.clearText(true);
                state->phase = 3;
            } else if (state->phase == 3 && !outputs.transitioning()) {
                if (background["token"] != state->before["token"]
                    || background["frames"].toInt() <= state->before["frames"].toInt()) {
                    fail("Clearing lyrics restarted the motion background");
                    return;
                }
                audience->grabWindow().save(folder + "/background-only.png");
                outputs.clearText(false);
                outputs.setCompositionMotion("push-up");
                outputs.advance(-1);
                outputs.advance(1);
                outputs.blackout("audience", true);
                if (outputs.transitioning() || !outputs.audienceBlack()
                    || outputs.snapshotId() != snapshot) {
                    fail("Rapid cues/blackout changed the session or left motion running");
                    return;
                }
                state->phase = 4;
            } else if (state->phase == 4) {
                const auto image = audience->grabWindow();
                if (image.pixelColor(image.width() / 2, image.height() / 2) != QColor(Qt::black)) {
                    fail("Blackout did not cover the composition");
                    return;
                }
                outputs.blackout("audience", false);
                outputs.advance(-1);
                state->phase = 5;
            } else if (state->phase == 5 || state->phase == 7) {
                if (outputs.transitioning() && outputs.transitionProgress() == 0) {
                    return;
                }
                if (!outputs.transitioning() || outputs.transitionProgress() <= 0
                    || background["token"] != state->before["token"]
                    || background["frames"].toInt() <= state->before["frames"].toInt()) {
                    fail("Rise/Zoom motion interrupted the background");
                    return;
                }
                audience->grabWindow().save(
                    folder + (state->phase == 5 ? "/rise-midpoint.png" : "/zoom-midpoint.png"));
                ++state->phase;
            } else if (state->phase == 6 && !outputs.transitioning()) {
                outputs.setCompositionMotion("zoom-in");
                outputs.advance(1);
                state->phase = 7;
            } else if (state->phase == 8 && !outputs.transitioning()) {
                auto black
                    = VisualLookup::find(root->contentItem(), "compositionBlackBackgroundButton");
                if (!black || !QMetaObject::invokeMethod(black, "clicked")
                    || !outputs.compositionBackground()["elements"].toList().isEmpty()
                    || outputs.liveIndex() != 1 || outputs.snapshotId() != snapshot) {
                    fail("Background cue changed the selected lyric or session");
                    return;
                }
                root->resize(1120, 760);
                state->phase = 9;
            } else if (state->phase == 9 || state->phase == 10) {
                for (const auto &name : { "outputPreviousButton", "outputNextButton",
                         "outputPlayButton", "outputAudioButton", "outputClearTextButton",
                         "outputAudienceBlackout", "stopPresentingButton" }) {
                    auto button = VisualLookup::find(root->contentItem(), name);
                    const auto edge = button ? button->mapToItem(root->contentItem(),
                                                   QPointF(button->width(), button->height()))
                                             : QPointF(-1, -1);
                    if (!button || !button->isVisible() || edge.x() > root->width()
                        || edge.y() > root->height() || button->height() < 32) {
                        fail("Transport actions must remain visible and usable at compact/wide "
                             "sizes");
                        return;
                    }
                }
                for (const auto &name :
                    { "mainOutputMonitor", "stageOutputMonitor", "ndiOutputMonitor" }) {
                    auto monitor = VisualLookup::find(root->contentItem(), name);
                    if (!monitor || !monitor->isVisible() || monitor->width() < 90) {
                        fail("Main, Stage and NDI monitors must all be visible");
                        return;
                    }
                }
                for (const auto &name : { "compositionLyricGrid", "compositionBackgroundGrid" }) {
                    auto grid = VisualLookup::find(root->contentItem(), name);
                    if (!grid || grid->width() < 250
                        || grid->height() < grid->property("cellHeight").toReal() - 8
                        || grid->mapToItem(
                                   root->contentItem(), QPointF(grid->width(), grid->height()))
                                .x()
                            > root->width()) {
                        root->grabWindow().save(folder + "/layout-failure.png");
                        qWarning() << name << (grid ? grid->size() : QSizeF())
                                   << (grid ? grid->property("cellHeight") : QVariant());
                        fail("Cue banks must fit a full card and remain inside compact/wide "
                             "windows");
                        return;
                    }
                }
                root->grabWindow().save(folder
                    + (state->phase == 9 ? "/composition-compact.png" : "/composition-wide.png"));
                if (state->phase == 9) {
                    root->resize(1900, 1050);
                    state->phase = 10;
                    return;
                }
                auto audio = VisualLookup::find(root->contentItem(), "outputAudioButton");
                QMetaObject::invokeMethod(audio, "clicked");
                if (!outputs.audioEnabled() || !audio->property("checked").toBool()) {
                    fail("Audio action must reflect its current state");
                    return;
                }
                QMetaObject::invokeMethod(audio, "clicked");
                auto clear = VisualLookup::find(root->contentItem(), "outputClearTextButton");
                auto black = VisualLookup::find(root->contentItem(), "outputAudienceBlackout");
                QMetaObject::invokeMethod(clear, "clicked");
                QMetaObject::invokeMethod(black, "clicked");
                if (!outputs.textCleared() || !outputs.audienceBlack()
                    || clear->property("text") != "Show text"
                    || black->property("text") != "Restore output") {
                    fail("Visibility actions must explain how to restore their active state");
                    return;
                }
                root->grabWindow().save(folder + "/transport-active-states.png");
                QMetaObject::invokeMethod(black, "clicked");
                QMetaObject::invokeMethod(clear, "clicked");
                if (!sender || !sender->start("Monitor verification", 1280, 720, 30, true, true)) {
                    fail("Could not start NDI diagnostic capture");
                    return;
                }
                sender->setVerificationPattern(true);
                state->phase = 11;
            } else if (state->phase == 11 && sender->framesCaptured() >= 10) {
                auto provider
                    = static_cast<QQuickImageProvider *>(engine.imageProvider("ndi-preview"));
                QSize size;
                const auto frame
                    = provider ? provider->requestImage("frame", &size, QSize(320, 180)) : QImage();
                auto preview = VisualLookup::find(root->contentItem(), "ndiSenderFramePreview");
                if (frame.isNull() || frame.pixelColor(1, 1) != QColor(Qt::red) || !preview
                    || preview->property("status").toInt() != 1) {
                    fail("NDI monitor must display the actual completed sender frame");
                    return;
                }
                root->grabWindow().save(folder + "/three-monitors-ndi.png");
                sender->stop();
                QMetaObject::invokeMethod(
                    VisualLookup::find(root->contentItem(), "presentationModeSelector"), "chosen",
                    Q_ARG(QString, "slides"));
                outputs.setCompositionEnabled(false);
                state->phase = 12;
            } else if (state->phase == 12) {
                auto bank = VisualLookup::find(root->contentItem(), "liveServiceOrder");
                auto authored = VisualLookup::find(root->contentItem(), "liveServiceSlide_0");
                if (!bank || bank->property("cueCount").toInt() != outputs.liveCount() || !authored
                    || authored->property("slide").toMap()["background"] != "#221133"
                    || authored->property("textOnlyPreview").toBool()
                    || outputs.compositionEnabled()) {
                    fail("Slides must share the cue bank and preserve authored backgrounds, "
                         "including slides without text");
                    return;
                }

                for (const auto &name :
                    { "mainOutputMonitor", "stageOutputMonitor", "ndiOutputMonitor" }) {
                    auto monitor = VisualLookup::find(root->contentItem(), name);
                    if (!monitor || !monitor->isVisible()) {
                        fail("All three monitors must also be present in slide mode");
                        return;
                    }
                }
                auto stoppedPreview
                    = VisualLookup::find(root->contentItem(), "ndiSenderFramePreview");
                if (!stoppedPreview || !stoppedPreview->property("source").toUrl().isEmpty()) {
                    fail("Stopping NDI must clear stale sender frames");
                    return;
                }
                const auto visibleBefore = outputs.audienceElements();
                const auto backgroundBefore = outputs.audienceBackground();
                auto modes = VisualLookup::find(root->contentItem(), "presentationModeSelector");
                QMetaObject::invokeMethod(modes, "chosen", Q_ARG(QString, "scripture"));
                if (outputs.compositionEnabled() || outputs.audienceElements() != visibleBefore
                    || outputs.audienceBackground() != backgroundBefore
                    || outputs.snapshotId() != snapshot) {
                    fail("Opening Scripture must preserve the current audience rendering");
                    return;
                }
                QMetaObject::invokeMethod(modes, "chosen", Q_ARG(QString, "slides"));
                root->grabWindow().save(folder + "/three-monitors-slides.png");
                auto button = VisualLookup::find(root->contentItem(), "serviceGridViewButton");
                if (!button || !QMetaObject::invokeMethod(button, "clicked")) {
                    fail("Service grid toggle is unavailable");
                    return;
                }
                state->phase = 13;
            } else if (state->phase == 13 || state->phase == 14) {
                auto cue = VisualLookup::find(root->contentItem(), "liveServiceSlide_0");
                if (!cue || cue->property("listMode").toBool() != (state->phase == 14)
                    || outputs.snapshotId() != snapshot || outputs.liveIndex() != 1) {
                    fail("Service view toggle changed the live cue or failed to switch layout");
                    return;
                }
                root->grabWindow().save(
                    folder + (state->phase == 13 ? "/service-grid.png" : "/service-list.png"));
                if (state->phase == 13) {
                    auto button = VisualLookup::find(root->contentItem(), "serviceListViewButton");
                    QMetaObject::invokeMethod(button, "clicked");
                    state->phase = 14;
                } else {
                    QMetaObject::invokeMethod(
                        VisualLookup::find(root->contentItem(), "presentationModeSelector"),
                        "chosen", Q_ARG(QString, "composition"));
                    outputs.setCompositionEnabled(true);
                    state->phase = 15;
                }
            } else if (state->phase == 15) {
                auto button = VisualLookup::find(root->contentItem(), "compositionListViewButton");
                if (!button || !QMetaObject::invokeMethod(button, "clicked")) {
                    fail("Composition list toggle is unavailable");
                    return;
                }
                state->phase = 16;
            } else if (state->phase == 16 || state->phase == 17) {
                auto cue = VisualLookup::find(root->contentItem(), "compositionLyric_1");
                if (!cue || cue->property("listMode").toBool() != (state->phase == 16)
                    || outputs.snapshotId() != snapshot || outputs.liveIndex() != 1) {
                    fail("Composition view toggle changed the live cue or failed to switch layout");
                    return;
                }
                root->grabWindow().save(
                    folder + (state->phase == 16 ? "/lyrics-list.png" : "/lyrics-grid.png"));
                if (state->phase == 16) {
                    auto button
                        = VisualLookup::find(root->contentItem(), "compositionGridViewButton");
                    QMetaObject::invokeMethod(button, "clicked");
                    state->phase = 17;
                } else {
                    auto tabs = VisualLookup::find(root->contentItem(), "presentationModeSelector");
                    QMetaObject::invokeMethod(tabs, "chosen", Q_ARG(QString, "scripture"));
                    state->phase = 18;
                }
            } else if (state->phase == 18) {
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                if (!browser || !browser->property("opened").toBool()) {
                    fail("Top-level Scripture mode did not open");
                    return;
                }
                auto chapter
                    = VisualLookup::find(root->contentItem(), "liveScriptureChapterPicker");
                if (!chapter || !QMetaObject::invokeMethod(chapter, "activated", Q_ARG(int, 1))
                    || browser->property("chapterIndex").toInt() != 1) {
                    fail("The live chapter picker must update the browsed chapter");
                    return;
                }
                QMetaObject::invokeMethod(browser, "openPassage", Q_ARG(QVariant, "engwebp"),
                    Q_ARG(QVariant, "JHN"), Q_ARG(QVariant, 3), Q_ARG(QVariant, 16),
                    Q_ARG(QVariant, 16));
                state->phase = 19;
            } else if (state->phase == 19) {
                auto quick = root->property("scriptureSession").value<QObject *>();
                if (!quick || quick->property("slides").toList().isEmpty()) {
                    return;
                }
                if (outputs.liveText() != "Your love will guide our way"
                    || outputs.snapshotId() != snapshot) {
                    fail("Browsing Scripture changed the live output");
                    return;
                }
                auto chapterPicker
                    = VisualLookup::find(root->contentItem(), "liveScriptureChapterPicker");
                auto chapterGrid = VisualLookup::find(root->contentItem(), "bibleChapterGrid");
                auto verseNumbers = VisualLookup::find(root->contentItem(), "bibleVerseGrid");
                if (!chapterPicker || !chapterPicker->isVisible() || !chapterGrid
                    || chapterGrid->isVisible() || !verseNumbers || verseNumbers->height() < 64) {
                    fail("Live Scripture must use a chapter picker and give verse navigation at "
                         "least two rows");
                    return;
                }
                auto pane = VisualLookup::find(root->contentItem(), "embeddedScripturePane");
                auto actions
                    = VisualLookup::find(root->contentItem(), "scripturePresentationActions");
                auto bank = VisualLookup::find(root->contentItem(), "compositionBackgroundBank");
                auto verses = VisualLookup::find(root->contentItem(), "scriptureVerseList");
                if (!pane || !actions || !bank || !verses || verses->height() < 32
                    || actions->mapToItem(pane, QPointF(0, actions->height())).y()
                        > pane->height() + 1
                    || actions->mapToItem(root->contentItem(), QPointF(0, actions->height())).y()
                        > bank->mapToItem(root->contentItem(), QPointF()).y()) {
                    root->grabWindow().save(folder + "/scripture-overlap-failure.png");
                    fail("Scripture actions and verse list must fit above the background bank");
                    return;
                }
                root->grabWindow().save(folder + "/scripture-tab.png");
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                const auto staged = quick->property("slides").toList();
                auto quickDialog = root->findChild<QObject *>("quickAddDialog");
                QMetaObject::invokeMethod(quickDialog, "open");
                auto other = root->property("quickAdd").value<QObject *>();
                QMetaObject::invokeMethod(other, "clearPreview");
                QMetaObject::invokeMethod(quickDialog, "close");
                if (quick->property("slides").toList() != staged) {
                    fail("Quick Add must not clear the Scripture preview");
                    return;
                }
                state->scriptureSelection
                    = engine.newQObject(browser).property("selected").toVariant().toList();
                auto backgroundCue = VisualLookup::find(
                    root->contentItem(), "compositionBackground_Motion background");
                if (!backgroundCue || !backgroundCue->isVisible()
                    || !QMetaObject::invokeMethod(backgroundCue, "clicked")
                    || outputs.liveText() != "Your love will guide our way"
                    || engine.newQObject(browser).property("selected").toVariant().toList()
                        != state->scriptureSelection) {
                    fail(
                        "Switching Scripture backgrounds changed the verse selection or live text");
                    return;
                }
                root->grabWindow().save(folder + "/scripture-backgrounds.png");
                QMetaObject::invokeMethod(browser, "presentSelection");
                state->phase = 20;
            } else if (state->phase == 20) {
                if (outputs.liveCount() <= 3 || !outputs.liveTitle().contains("John 3:16")) {
                    fail("Present verse did not append and take Scripture live");
                    return;
                }
                root->grabWindow().save(folder + "/scripture-live.png");
                root->resize(1120, 760);
                state->phase = 22;
            } else if (state->phase == 22 || state->phase == 34) {
                auto backgroundCue = VisualLookup::find(
                    root->contentItem(), "compositionBackground_Motion background");
                if ((!backgroundCue || !backgroundCue->isVisible()) && state->phase == 22) {
                    auto toggle
                        = VisualLookup::find(root->contentItem(), "scriptureBackgroundsToggle");
                    if (toggle) {
                        QMetaObject::invokeMethod(toggle, "clicked");
                    }
                    state->phase = 34;
                    return;
                }
                if (!backgroundCue || !backgroundCue->isVisible()
                    || !QMetaObject::invokeMethod(backgroundCue, "clicked")) {
                    fail("Compact Scripture background bank is unavailable");
                    return;
                }
                state->phase = 23;
            } else if (state->phase == 23) {
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                if (!browser || !browser->property("opened").toBool()
                    || engine.newQObject(browser).property("selected").toVariant().toList()
                        != state->scriptureSelection
                    || !outputs.liveTitle().contains("John 3:16")) {
                    fail("Compact background switching must return to the selected Scripture");
                    return;
                }
                auto chapterPicker
                    = VisualLookup::find(root->contentItem(), "liveScriptureChapterPicker");
                auto chapterGrid = VisualLookup::find(root->contentItem(), "bibleChapterGrid");
                auto verseNumbers = VisualLookup::find(root->contentItem(), "bibleVerseGrid");
                if (!chapterPicker || !chapterPicker->isVisible() || !chapterGrid
                    || chapterGrid->isVisible() || !verseNumbers || verseNumbers->height() < 64) {
                    fail("Live Scripture must use a chapter picker and give verse navigation at "
                         "least two rows");
                    return;
                }
                auto pane = VisualLookup::find(root->contentItem(), "embeddedScripturePane");
                auto actions
                    = VisualLookup::find(root->contentItem(), "scripturePresentationActions");
                auto bank = VisualLookup::find(root->contentItem(), "compositionBackgroundBank");
                auto verses = VisualLookup::find(root->contentItem(), "scriptureVerseList");
                if (!pane || !actions || !bank || !verses || verses->height() < 32
                    || actions->mapToItem(pane, QPointF(0, actions->height())).y()
                        > pane->height() + 1
                    || actions->mapToItem(root->contentItem(), QPointF(0, actions->height())).y()
                        > bank->mapToItem(root->contentItem(), QPointF()).y()) {
                    root->grabWindow().save(folder + "/scripture-overlap-failure.png");
                    fail("Scripture actions and verse list must fit above the background bank");
                    return;
                }
                root->grabWindow().save(folder + "/scripture-backgrounds-compact.png");
                auto tabs = VisualLookup::find(root->contentItem(), "presentationModeSelector");
                QMetaObject::invokeMethod(tabs, "chosen", Q_ARG(QString, "composition"));
                state->phase = 21;
            } else if (state->phase == 21) {
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                if (browser && browser->property("opened").toBool()) {
                    fail("Scripture retained keyboard focus after returning to Slides");
                    return;
                }
                auto settings = VisualLookup::find(root->contentItem(), "transportOutputSettings");
                if (!settings || !QMetaObject::invokeMethod(settings, "clicked")) {
                    fail("Output settings action is unavailable");
                    return;
                }
                state->phase = 24;
            } else if (state->phase == 24) {
                auto popup = root->findChild<QObject *>("compositionOutputSettings");
                if (!popup || !popup->property("opened").toBool()
                    || !outputs.compositionEnabled()) {
                    fail("Output settings must open without leaving composition");
                    return;
                }
                QMetaObject::invokeMethod(popup, "close");
                auto stop = VisualLookup::find(root->contentItem(), "stopPresentingButton");
                if (!stop || stop->property("text") != "Stop presenting") {
                    fail("Live output must offer Stop presenting");
                    return;
                }
                QMetaObject::invokeMethod(stop, "clicked");
                state->phase = 25;
            } else if (state->phase == 25) {
                auto start = VisualLookup::find(root->contentItem(), "stopPresentingButton");
                if (outputs.audienceEnabled() || outputs.stageEnabled() || outputs.playing()
                    || !start || start->property("text") != "Start presenting"
                    || !start->property("enabled").toBool()) {
                    fail("Stopped output must offer an enabled Start presenting action");
                    return;
                }
                root->grabWindow().save(folder + "/transport-ready.png");
                QMetaObject::invokeMethod(start, "clicked");
                state->phase = 26;
            } else if (state->phase == 26) {
                auto stop = VisualLookup::find(root->contentItem(), "stopPresentingButton");
                if (!outputs.audienceEnabled() || !outputs.playing()
                    || stop->property("text") != "Stop presenting"
                    || !outputs.liveTitle().contains("John 3:16")) {
                    fail("Start must resume the selected Scripture and offer Stop");
                    return;
                }
                QMetaObject::invokeMethod(stop, "clicked");
                if (outputs.audienceEnabled() || outputs.playing()) {
                    fail("Stop did not close output and pause background");
                    return;
                }
                auto modes = VisualLookup::find(root->contentItem(), "presentationModeSelector");
                QMetaObject::invokeMethod(modes, "chosen", Q_ARG(QString, "scripture"));
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                QMetaObject::invokeMethod(browser, "openPassage", Q_ARG(QVariant, "engwebp"),
                    Q_ARG(QVariant, "JHN"), Q_ARG(QVariant, 3), Q_ARG(QVariant, 16),
                    Q_ARG(QVariant, 16));
                state->phase = 27;
            } else if (state->phase == 27) {
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                const auto versions
                    = engine.newQObject(browser).property("versions").toVariant().toList();
                int target = -1;
                for (int i = 0; i < versions.size(); ++i) {
                    if (versions[i].toMap()["id"] == "tel2017") {
                        target = i;
                    }
                }
                auto picker = VisualLookup::find(root->contentItem(), "bibleVersionPicker");
                if (!picker || target < 0) {
                    fail("Translation preservation fixture is unavailable");
                    return;
                }
                picker->setProperty("currentIndex", target);
                QMetaObject::invokeMethod(picker, "activated", Q_ARG(int, target));
                state->phase = 28;
            } else if (state->phase == 28) {
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                auto wrapped = engine.newQObject(browser);
                if (wrapped.property("book").toVariant().toMap()["code"] != "JHN"
                    || wrapped.property("chapter").toVariant().toMap()["chapter"].toInt() != 3
                    || browser->property("highlightedVerse").toInt() != 16) {
                    fail("Changing Bible must retain the canonical book/chapter/verse");
                    return;
                }
                auto search = VisualLookup::find(root->contentItem(), "scriptureSearch");
                search->setProperty("text", "John 3:16-17");
                QMetaObject::invokeMethod(browser, "refresh");
                state->phase = 29;
            } else if (state->phase == 29) {
                auto select = VisualLookup::find(root->contentItem(), "scriptureSelectResults");
                if (!select || select->property("text") != "Select results") {
                    fail("Search selection must be labelled Select results");
                    return;
                }
                QMetaObject::invokeMethod(select, "clicked");
                state->phase = 30;
            } else if (state->phase == 30) {
                auto preview = VisualLookup::find(root->contentItem(), "scriptureDraftPreview");
                auto controller = root->property("scriptureSession").value<QObject *>();
                if (!preview || controller->property("slides").toList().size() < 2) {
                    fail("Multi-page Scripture preview is unavailable");
                    return;
                }
                preview->setProperty("page", 1);
                const auto expected
                    = controller->property("slides").toList()[1].toMap()["name"].toString();
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                QMetaObject::invokeMethod(browser, "presentSelection");
                if (outputs.liveTitle() != expected || outputs.audienceEnabled()) {
                    fail("Present must take the visible preview page without enabling stopped "
                         "output");
                    return;
                }
                root->grabWindow().save(folder + "/scripture-translation-preview-page.png");
                state->phase = 31;
            } else if (state->phase == 31) {
                auto browser = root->findChild<QObject *>("scriptureSessionBible");
                // Normal card clicks replace the previous passage, even when clicked
                // twice, and a rapid take must not use the previous preview page.
                auto choose = [&](int index, int modifiers = Qt::NoModifier) {
                    QMetaObject::invokeMethod(browser, "chooseWithModifiers",
                        Q_ARG(QVariant, index), Q_ARG(QVariant, modifiers));
                };
                choose(0);
                QMetaObject::invokeMethod(browser, "presentSelection");
                if (!outputs.liveTitle().contains("John 3:16")) {
                    fail("First verse card click must present that verse");
                    return;
                }
                choose(1);
                QMetaObject::invokeMethod(browser, "presentSelection");
                if (!outputs.liveTitle().contains("John 3:17")
                    || engine.newQObject(browser).property("selected").toVariant().toList()
                        != QVariantList { 1 }) {
                    fail("A new card click must replace the previous verse before Present");
                    return;
                }
                choose(1);
                QMetaObject::invokeMethod(browser, "presentSelection");
                if (!outputs.liveTitle().contains("John 3:17")) {
                    fail("Clicking the selected verse again must not return to an older verse");
                    return;
                }
                choose(0);
                choose(1, Qt::ShiftModifier);
                if (engine.newQObject(browser).property("selected").toVariant().toList().size()
                    != 2) {
                    fail("Shift-click must retain deliberate passage selection");
                    return;
                }
                choose(0, Qt::ControlModifier);
                if (engine.newQObject(browser).property("selected").toVariant().toList()
                    != QVariantList { 1 }) {
                    fail("Control-click must toggle individual passage verses");
                    return;
                }
                root->resize(1900, 1050);
                auto list = VisualLookup::find(root->contentItem(), "scriptureVerseList");
                QMetaObject::invokeMethod(list, "positionViewAtBeginning");
                state->phase = 32;
            } else if (state->phase == 32) {
                // Resize/layout can move the list after the prior scroll request.
                auto list = VisualLookup::find(root->contentItem(), "scriptureVerseList");
                QMetaObject::invokeMethod(list, "positionViewAtBeginning");
                state->phase = 35;
            } else if (state->phase == 35) {
                auto area = VisualLookup::find(root->contentItem(), "scriptureVersePointer_0");
                if (!area || !area->isVisible()) {
                    fail("Verse card pointer target is unavailable");
                    return;
                }
                const auto point
                    = area->mapToItem(root->contentItem(), QPointF(area->width() / 2, 16));
                const auto global = root->mapToGlobal(point);
                auto pointer = [&](QEvent::Type type, Qt::MouseButtons buttons) {
                    QMouseEvent event(type, point, global, Qt::LeftButton, buttons, Qt::NoModifier);
                    QCoreApplication::sendEvent(root, &event);
                };
                pointer(QEvent::MouseButtonPress, Qt::LeftButton);
                pointer(QEvent::MouseButtonRelease, Qt::NoButton);
                if (!outputs.liveTitle().contains("John 3:17")) {
                    fail("A single pointer click must only preview the verse");
                    return;
                }
                const int count = outputs.liveCount();
                pointer(QEvent::MouseButtonPress, Qt::LeftButton);
                pointer(QEvent::MouseButtonDblClick, Qt::LeftButton);
                pointer(QEvent::MouseButtonRelease, Qt::NoButton);
                if (!outputs.liveTitle().contains("John 3:16") || outputs.liveCount() != count
                    || outputs.audienceEnabled()) {
                    root->grabWindow().save(folder + "/double-click-failure.png");
                    qWarning() << "Double click state" << point << outputs.liveTitle()
                               << outputs.liveCount() << count;
                    fail(
                        "Double-click must present the clicked verse once without enabling output");
                    return;
                }
                auto standby
                    = VisualLookup::find(root->contentItem(), "transportStandbyMediaButton");
                const auto previousIndex = outputs.liveIndex();
                if (!standby || !outputs.setDefaultImage(QUrl::fromLocalFile(video))) {
                    fail("The dock must offer standby media");
                    return;
                }
                QMetaObject::invokeMethod(standby, "clicked");
                if (!outputs.defaultImageShowing() || !standby->property("checked").toBool()
                    || outputs.audienceEnabled()) {
                    fail("Dock standby must show media without enabling stopped output");
                    return;
                }
                QMetaObject::invokeMethod(standby, "clicked");
                if (outputs.defaultImageShowing() || outputs.liveIndex() != previousIndex
                    || outputs.audienceEnabled()) {
                    fail("Dock standby must resume the same slide");
                    return;
                }
                outputs.removeDefaultImage();
                QMetaObject::invokeMethod(standby, "clicked");
                auto settings = root->findChild<QObject *>("dockStandbyMediaSettings");
                if (!settings || !settings->property("opened").toBool()) {
                    // Popup opening is animated; visible is set before opened.
                    if (!settings || !settings->property("visible").toBool()) {
                        fail("Unconfigured dock standby must open its media settings");
                        return;
                    }
                }
                QMetaObject::invokeMethod(settings, "close");
                auto editor = root->findChild<QObject *>("textPresetEditor");
                if (!editor || !QMetaObject::invokeMethod(editor, "begin", Q_ARG(QVariant, true))) {
                    fail("Custom text preset editor must open from a built-in preset");
                    return;
                }
                state->phase = 33;
            } else if (state->phase == 33) {
                auto editor = root->findChild<QObject *>("textPresetEditor");
                if (!editor || !editor->property("opened").toBool() || outputs.audienceEnabled()) {
                    fail("Text preset draft must stay separate from live output");
                    return;
                }
                root->grabWindow().save(folder + "/custom-text-preset-editor.png");
                QMetaObject::invokeMethod(editor, "close");
                auto listener = qobject_cast<ScriptureListener *>(
                    root->property("scriptureListener").value<QObject *>());
                if (!listener) {
                    fail("Spoken Scripture controller must be available");
                    return;
                }
                state->before
                    = { { "count", outputs.liveCount() }, { "index", outputs.liveIndex() } };
                const auto browser = root->findChild<QObject *>("scriptureSessionBible");
                const auto settings = browser->property("sessionPreferences").toMap();
                if (listener->translation() != settings["bible"].toString()
                    || listener->secondaryTranslation() != settings["second"].toString()) {
                    fail("Listening must follow Scripture mode's primary and second Bible");
                    return;
                }
                listener->clear();
                listener->acceptTranscript("keerthanalu mudu aaru");
                if (listener->suggestions().size() != 1 || outputs.audienceEnabled()) {
                    fail("A spoken reference must stage one private suggestion");
                    return;
                }
                state->phase = 36;
            } else if (state->phase == 36) {
                auto listener = qobject_cast<ScriptureListener *>(
                    root->property("scriptureListener").value<QObject *>());
                const auto id = listener->suggestions().first().toMap()["id"].toString();
                auto preview
                    = VisualLookup::find(root->contentItem(), "spokenScripturePreview_" + id);
                if (!preview || !preview->isVisible()
                    || outputs.liveCount() != state->before["count"].toInt()
                    || outputs.liveIndex() != state->before["index"].toInt()) {
                    fail("Spoken suggestion must be visible without changing live content");
                    return;
                }
                QMetaObject::invokeMethod(preview, "clicked");
                state->phase = 37;
            } else if (state->phase == 37) {
                auto preview = root->findChild<QObject *>("spokenScripturePreview");
                auto action
                    = VisualLookup::find(root->contentItem(), "spokenScripturePresentPassage");
                if (!preview || !preview->property("opened").toBool() || !action
                    || outputs.liveCount() != state->before["count"].toInt()
                    || outputs.liveIndex() != state->before["index"].toInt()) {
                    fail("Spoken Scripture preview must leave output unchanged");
                    return;
                }
                root->grabWindow().save(folder + "/spoken-scripture-preview.png");
                QMetaObject::invokeMethod(action, "clicked");
                auto listener = qobject_cast<ScriptureListener *>(
                    root->property("scriptureListener").value<QObject *>());
                if (listener->preview()->readingLocation()["book"] != "PSA"
                    || listener->preview()->readingLocation()["chapter"].toInt() != 3
                    || listener->preview()->readingLocation()["verse"].toInt() != 6
                    || outputs.audienceEnabled()) {
                    fail("Explicit Present must add the suggested verse without enabling stopped "
                         "output");
                    return;
                }
                listener->stop();
                listener->clear();
                timer->stop();
                qInfo()
                    << "Composition smoke passed: lyric cue banks, Fade/Rise/Zoom, shared motion "
                       "clock, "
                       "persistent video decoder, clear lyrics, rapid cues, blackout, stop and "
                       "spoken Scripture suggestions.";
                qApp->exit(0);
            }
        });
    timer->start();
}
