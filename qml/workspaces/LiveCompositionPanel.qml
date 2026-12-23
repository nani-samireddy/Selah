pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
    id: panel

    required property var host
    readonly property var controller: host.outputs
    property string mode: "composition"
    readonly property bool composing: mode !== "slides"
    property string selectedGroup: "all"
    property string section: "slides"
    readonly property var textPresets: controller.compositionTextPresets
    readonly property bool textPresetEditorOpen: textPresetEditor.opened
    property bool scriptureBackgroundsExpanded: false
    readonly property bool compactScripture: section === "scripture" && height < 600
    readonly property bool backgroundCardsVisible: section === "slides"
                                                   || scriptureBackgroundsExpanded
    readonly property var groups: {
        let result = [
                {
                    text: panel.composing ? "All lyric cues" : "All slides",
                    value: "all"
                }
            ];
        for (const slide of controller.liveOrder) {
            const key = slide.itemId || "presentation";
            if (!result.some(group => group.value === key))
                result.push({
                                text: slide.itemTitle || "Presentation",
                                value: key
                            });
        }
        return result;
    }
    readonly property var lyrics: controller.liveOrder.filter(row => (selectedGroup === "all" || (
                                                                         row.itemId
                                                                         || "presentation")
                                                                     === selectedGroup) && (
                                      !composing || (row.slide.elements || []).some(layer
                                                                                    => layer.kind
                                                                                       === "text"
                                                                                       && layer.visible
                                                                                       !== false)))
    readonly property var cueGroups: {
        let result = [];
        for (const row of lyrics) {
            const key = row.itemId || "presentation";
            let group = result[result.length - 1];
            if (!group || group.id !== key) {
                group = {
                    id: key,
                    title: row.itemTitle || "Presentation",
                    slides: []
                };
                result.push(group);
            }
            group.slides.push(row);
        }
        return result;
    }
    readonly property var backgrounds: host.library.assets.filter(asset => (asset.kind === "image"
                                                                           || asset.kind
                                                                           === "video")
                                       && backgroundTags.matches(asset) && (asset.name + " " + (
                                                                                asset.tags
                                                                                || []).join(
                                                                                " ")).toLowerCase(
                                           ).includes(backgroundSearch.text.toLowerCase()))

    signal sectionRequested(string section)

    function takeBackground(asset) {
        if (controller.setCompositionBackground(asset)) {
            controller.compositionEnabled = true;
            if (compactScripture)
                scriptureBackgroundsExpanded = false;
        }
    }

    function cueTitle(row) {
        const prefix = (row.itemTitle || "") + " · ";
        const title = (row.title || "").startsWith(prefix) ? row.title.slice(prefix.length) :
                                                             row.title;
        return String(row.index + 1).padStart(2, "0") + " · " + title;
    }

    objectName: "liveCompositionPanel"
    spacing: 12

    onSectionChanged: {
        if (section === "scripture")
            scriptureBackgroundsExpanded = height >= 600;
    }
    Component.onCompleted: host.library.refresh()

    TextPresetDialog {
        id: textPresetEditor

        controller: panel.controller
    }

    SquircleSurface {
        Layout.preferredWidth: Math.max(300, Math.min(520, panel.width * 0.32))
        Layout.preferredHeight: monitorColumn.implicitHeight + 24
        Layout.maximumHeight: panel.height
        Layout.alignment: Qt.AlignTop
        color: LibraryStyle.panel
        border.color: LibraryStyle.divider
        radius: 10

        ColumnLayout {
            id: monitorColumn

            anchors.fill: parent
            anchors.margins: 12
            spacing: panel.height < 540 ? 8 : 14

            LiveSlideCard {
                objectName: "mainOutputMonitor"
                controller: panel.controller
                heading: "MAIN"
                previewHeightLimit: panel.height < 560 ? 125 : 10000
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10

                OutputMonitorCard {
                    host: panel.host
                    role: "stage"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                }

                OutputMonitorCard {
                    host: panel.host
                    role: "ndi"
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                }
            }

            StudioRule {
                visible: panel.composing
            }

            RowLayout {
                visible: panel.composing

                Text {
                    text: "LYRIC MOTION"
                    color: LibraryStyle.text
                    font.pixelSize: LibraryStyle.typeMetadata
                    font.letterSpacing: 1
                    Layout.fillWidth: true
                }

                Text {
                    text: "Applies to text only"
                    color: LibraryStyle.muted
                    font.pixelSize: LibraryStyle.typeMetadata
                }
            }

            RowLayout {
                visible: panel.composing

                LibraryCombo {
                    objectName: "compositionMotionSelector"
                    model: ["Cut", "Fade", "Rise", "Zoom"]
                    currentIndex: ["cut", "fade", "push-up", "zoom-in"].indexOf(
                        panel.controller.compositionMotion)
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Accessible.name: "Lyric motion"

                    onActivated: index => panel.controller.compositionMotion = ["cut", "fade",
                                                                                "push-up",
                                                                                "zoom-in"][index]
                }

                LibraryCombo {
                    model: ["Quick · 250 ms", "Gentle · 450 ms", "Slow · 800 ms"]
                    currentIndex: panel.controller.compositionDuration <= 250 ? 0 :
                                                                                panel.controller.compositionDuration
                                                                                <= 450 ? 1 : 2
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Accessible.name: "Lyric motion duration"

                    onActivated: index => panel.controller.compositionDuration = [250, 450,
                                                                                  800][index]
                }
            }

            RowLayout {
                visible: panel.composing
                Layout.fillHeight: false

                StudioIcon {
                    name: "image"
                    tone: LibraryStyle.text
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 4

                    Text {
                        text: "CURRENT BACKGROUND"
                        color: LibraryStyle.muted
                        font.pixelSize: LibraryStyle.typeMetadata
                        font.letterSpacing: 0.8
                    }

                    Text {
                        text: panel.controller.compositionBackground.name || "Black"
                        color: LibraryStyle.text
                        font.pixelSize: LibraryStyle.typeMetadata
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            StudioRule {
                visible: panel.height > 600
            }

            ColumnLayout {
                visible: panel.height > 600
                Layout.fillWidth: true
                spacing: 5

                Text {
                    text: "UP NEXT"
                    color: LibraryStyle.muted
                    font.pixelSize: LibraryStyle.typeMetadata
                    font.letterSpacing: 1
                }

                Text {
                    text: panel.controller.nextTitle || "End of presentation"
                    color: LibraryStyle.text
                    font.pixelSize: LibraryStyle.typeMetadata
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        spacing: panel.height < 540 ? 6 : 12

        RowLayout {
            objectName: "compositionContentToolbar"
            visible: panel.section === "slides"
            Layout.fillWidth: true
            spacing: 8

            Text {
                visible: panel.section === "slides"
                text: panel.lyrics.length + " cues"
                color: LibraryStyle.muted
                font.pixelSize: LibraryStyle.typeMetadata
            }

            LibraryCombo {
                objectName: "compositionCueFilter"
                visible: panel.section === "slides"
                model: panel.groups
                textRole: "text"
                valueRole: "value"
                currentIndex: Math.max(0, panel.groups.findIndex(group => group.value
                                                                          === panel.selectedGroup))
                Layout.preferredWidth: Math.min(300, lyricGrid.width * 0.45)
                Accessible.name: panel.composing ? "Filter lyric cues by service item" :
                                                   "Filter slides by service item"

                onActivated: index => panel.selectedGroup = panel.groups[index].value
            }

            CueViewToggle {
                id: lyricView

                visible: panel.section === "slides"
                category: panel.composing ? "Present/CompositionCueView" : "Present/ServiceCueView"
                defaultMode: panel.composing ? "grid" : "list"
                namePrefix: panel.composing ? "composition" : "service"

                onViewModeChanged: Qt.callLater(lyricGrid.revealCurrent)
            }

            Item {
                Layout.fillWidth: true
            }
        }

        RowLayout {
            objectName: "compositionTextToolbar"
            Layout.fillWidth: true
            visible: panel.composing
            Layout.fillHeight: false

            LibraryCaption {
                text: "Layer style"
                font.pixelSize: LibraryStyle.typeMetadata
            }

            LibraryCombo {
                objectName: "compositionTextPresetSelector"
                model: panel.textPresets
                textRole: "text"
                valueRole: "value"
                currentIndex: Math.max(0, panel.textPresets.findIndex(preset => preset.value
                                                                                === panel.controller.compositionTextPreset))
                Layout.fillWidth: true
                Layout.maximumWidth: 360
                Accessible.name: "Live layer style"
                placeholderText: "Select a layer style…"

                onActivated: index => panel.controller.compositionTextPreset
                                      = panel.textPresets[index].value
            }

            LibraryButton {
                iconName: "plus"
                Accessible.name: "Create layer style"
                hint: "Create layer style"

                onClicked: textPresetEditor.begin(true)
            }

            LibraryButton {
                iconName: "settings-2"
                Accessible.name: "Edit or copy layer style"
                hint: "Edit or copy layer style"

                onClicked: textPresetEditor.begin(false)
            }

            Item {
                Layout.fillWidth: true
            }
        }

        EmbeddedScriptureSession {
            objectName: "embeddedScripturePane"
            clip: true
            Layout.minimumHeight: 0
            Layout.preferredHeight: 1
            host: panel.host
            visible: panel.section === "scripture" && !(panel.compactScripture
                                                        && panel.scriptureBackgroundsExpanded
                                                        && panel.composing)
            active: visible && panel.visible
            Layout.fillWidth: true
            Layout.fillHeight: true

            onBackRequested: panel.sectionRequested("slides")
        }

        SquircleSurface {
            visible: panel.section === "slides"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: 3
            Layout.minimumHeight: lyricGrid.cellHeight + 44
            color: LibraryStyle.panel
            border.color: LibraryStyle.divider
            radius: 10

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                ListView {
                    id: lyricGrid

                    readonly property real cellWidth: lyricView.viewMode === "list" ? width : width
                                                                                      / Math.max(2,
                                                                                                 Math.floor(
                                                                                                     width / (panel.height
                                                                                                              < 540 ? 128 :
                                                                                                                      180)))
                    readonly property real cellHeight: lyricView.viewMode === "list" ? 108 :
                                                                                       cellWidth
                                                                                       * 9 / 16 + 28
                    readonly property int cueCount: panel.lyrics.length
                    readonly property int activeCue: panel.controller.liveIndex

                    function revealCurrent() {
                        if (currentIndex < 0)
                            return;
                        if (!itemAtIndex(currentIndex))
                            positionViewAtIndex(currentIndex, ListView.Beginning);
                        Qt.callLater(function () {
                            const group = itemAtIndex(currentIndex);
                            if (!group)
                                return;
                            const target = group.activeCard();
                            if (!target)
                                return;
                            const top = target.mapToItem(contentItem, 0, 0).y;
                            const bottom = top + target.height;
                            if (top < contentY)
                                contentY = Math.max(originY, top - 30);
                            else if (bottom > contentY + height)
                                contentY = bottom - height;
                        });
                    }

                    objectName: panel.composing ? "compositionLyricGrid" : "liveServiceOrder"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 16
                    model: panel.cueGroups
                    currentIndex: panel.cueGroups.findIndex(group => group.slides.some(row
                                                                                       => row.index
                                                                                          === panel.controller.liveIndex))

                    ScrollBar.vertical: ScrollBar {
                    }
                    delegate: Column {
                        id: cueGroup

                        required property var modelData

                        function activeCard() {
                            return groupCues.itemAt(modelData.slides.findIndex(row => row.index
                                                                                      === panel.controller.liveIndex));
                        }

                        width: lyricGrid.width
                        spacing: 8

                        RowLayout {
                            width: parent.width - 8

                            Text {
                                objectName: "cueGroupHeading_" + cueGroup.modelData.id
                                text: cueGroup.modelData.title
                                color: LibraryStyle.text
                                font.pixelSize: LibraryStyle.typeControl
                                font.weight: Font.Medium
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Text {
                                text: cueGroup.modelData.slides.length + (
                                          cueGroup.modelData.slides.length === 1 ? " slide" :
                                                                                   " slides")
                                color: LibraryStyle.muted
                                font.pixelSize: LibraryStyle.typeMetadata
                            }
                        }

                        Grid {
                            width: parent.width
                            columns: lyricView.viewMode === "list" ? 1 : Math.max(2, Math.round(
                                                                                      width / lyricGrid.cellWidth))
                            spacing: 8

                            Repeater {
                                id: groupCues

                                model: cueGroup.modelData.slides

                                CompositionCue {
                                    required property var modelData

                                    textAppearance: panel.composing
                                                    ? panel.controller.compositionTextStyle : ({})
                                    width: lyricGrid.cellWidth - 8
                                    height: lyricGrid.cellHeight - 8
                                    listMode: lyricView.viewMode === "list"
                                    objectName: (panel.composing ? "compositionLyric_" :
                                                                   "liveServiceSlide_")
                                                + modelData.index
                                    title: panel.cueTitle(modelData)
                                    subtitle: ""
                                    textOnlyPreview: panel.composing
                                    slide: modelData.slide
                                    current: modelData.index === panel.controller.liveIndex &&
                                             !panel.controller.textCleared

                                    onClicked: {
                                        panel.controller.compositionEnabled = panel.composing;
                                        panel.controller.advance(modelData.index
                                                                 - panel.controller.liveIndex);
                                        if (panel.controller.defaultImageShowing)
                                            panel.controller.showDefaultImage(false);
                                        panel.controller.clearText(false);
                                        panel.forceActiveFocus();
                                    }
                                }
                            }
                        }
                    }

                    onActiveCueChanged: Qt.callLater(revealCurrent)
                    onCurrentIndexChanged: Qt.callLater(revealCurrent)

                    Text {
                        anchors.centerIn: parent
                        width: parent.width - 20
                        visible: lyricGrid.count === 0
                        text: "Load a program above, or use Quick Add to add content."
                        color: LibraryStyle.muted
                        wrapMode: Text.Wrap
                        horizontalAlignment: Text.AlignHCenter
                    }
                }
            }
        }

        SquircleSurface {
            objectName: "compositionBackgroundBank"
            visible: panel.composing
            Layout.fillWidth: true
            Layout.fillHeight: panel.section === "slides" || (panel.compactScripture
                                                              && panel.scriptureBackgroundsExpanded)
            Layout.preferredHeight: 2
            Layout.minimumHeight: panel.backgroundCardsVisible ? backgroundGrid.cellHeight + 88 : 52
            Layout.maximumHeight: !panel.backgroundCardsVisible ? 52 : panel.section
                                                                  === "scripture" &&
                                                                  !panel.compactScripture
                                                                  ? backgroundGrid.cellHeight + 88 :
                                                                    100000
            color: LibraryStyle.panel
            border.color: LibraryStyle.divider
            radius: 10

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 10

                RowLayout {
                    StudioIcon {
                        name: "image"
                        tone: LibraryStyle.text
                    }

                    Text {
                        text: "Backgrounds"
                        color: LibraryStyle.text
                        font.pixelSize: LibraryStyle.typeBody
                        font.weight: Font.Medium
                    }

                    StudioButton {
                        objectName: "scriptureBackgroundsToggle"
                        visible: panel.section === "scripture"
                        iconName: panel.scriptureBackgroundsExpanded ? "chevron-up" : "chevron-down"
                        hint: panel.scriptureBackgroundsExpanded ? "Hide backgrounds" :
                                                                   "Show backgrounds"
                        quiet: true
                        selected: panel.scriptureBackgroundsExpanded
                        implicitWidth: 28

                        onClicked: panel.scriptureBackgroundsExpanded =
                                   !panel.scriptureBackgroundsExpanded
                    }

                    LibraryField {
                        id: backgroundSearch

                        Layout.fillWidth: true
                        Layout.minimumWidth: 90
                        placeholderText: "Search names or tags…"
                        leadingIcon: "search"
                        Accessible.name: "Search composition backgrounds"
                    }

                    MediaTagFilter {
                        id: backgroundTags

                        objectName: "backgroundTagFilter"
                        library: panel.host.library
                        Layout.preferredWidth: 125
                    }

                    LibraryButton {
                        objectName: "compositionBlackBackgroundButton"
                        text: "Black"

                        onClicked: panel.takeBackground({})
                    }

                    LibraryButton {
                        text: "From slide"
                        hint: "Use the current slide background"

                        onClicked: {
                            panel.controller.useSlideBackground();
                            panel.controller.compositionEnabled = true;
                        }
                    }

                    LibraryButton {
                        text: "Import"
                        iconName: "plus"

                        onClicked: panel.host.importLibraryMedia()
                    }
                }

                MediaCueBank {
                    id: backgroundGrid

                    visible: panel.backgroundCardsVisible
                    objectName: "compositionBackgroundGrid"
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    minimumCardWidth: panel.height < 540 ? 116 : 136
                    compact: panel.height < 540
                    assets: panel.backgrounds
                    tagSelection: backgroundTags.selection
                    currentSources: (panel.controller.compositionBackground.elements || []).map(
                                        layer => layer.source)

                    onChosen: asset => panel.takeBackground(asset)
                }
            }
        }
    }
}
