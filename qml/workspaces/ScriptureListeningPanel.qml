pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: panel

    required property var host
    property bool composition: false
    readonly property var controller: host.scriptureListener
    readonly property bool settingsOpen: passage.opened
    property string selectedId: ""
    property string selectedHeard: ""
    property bool selectedAmbiguous: false

    function previewSuggestion(candidate) {
        if (controller.previewSuggestion(candidate.id)) {
            selectedId = candidate.id;
            selectedHeard = candidate.heard;
            selectedAmbiguous = candidate.ambiguous;
            passage.open();
        }
    }

    objectName: "scriptureListeningPanel"
    visible: controller.active || controller.starting || controller.suggestions.length > 0
    implicitHeight: listeningContent.implicitHeight

    ColumnLayout {
        id: listeningContent

        anchors.fill: parent
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 7
                Layout.preferredHeight: 7
                radius: 4
                color: panel.controller.active ? LibraryStyle.focus : LibraryStyle.muted
            }

            Text {
                text: panel.controller.status
                color: LibraryStyle.text
                font.pixelSize: LibraryStyle.typeMetadata
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            ProgressBar {
                visible: panel.controller.active
                from: 0
                to: 0.15
                value: panel.controller.level
                Layout.preferredWidth: 60
                Accessible.name: "Microphone input level"
            }

            LibraryButton {
                visible: panel.controller.suggestions.length > 0
                iconName: "x"
                hint: "Clear Scripture suggestions"
                quiet: true

                onClicked: panel.controller.clear()
            }
        }

        LibraryCaption {
            objectName: "scriptureListeningLastHeard"
            visible: panel.controller.active && panel.controller.lastHeard.length > 0
            text: "Last heard: “" + panel.controller.lastHeard + "”"
            Layout.fillWidth: true
            maximumLineCount: 2
            wrapMode: Text.Wrap
            elide: Text.ElideRight
        }

        ListView {
            id: suggestions

            visible: count > 0
            Layout.fillWidth: true
            Layout.preferredHeight: 60
            orientation: ListView.Horizontal
            spacing: 8
            clip: true
            model: panel.controller.suggestions
            Accessible.name: "Suggested Scripture passages"

            delegate: SquircleSurface {
                id: candidate

                required property var modelData

                width: 310
                height: 60
                radius: 8
                color: LibraryStyle.field
                border.color: LibraryStyle.border

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 8

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        Text {
                            text: candidate.modelData.reference
                            color: LibraryStyle.text
                            font.pixelSize: LibraryStyle.typeBody
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: candidate.modelData.ambiguous ? "Review detected reference" :
                                                                  "Heard from speaker"
                            color: LibraryStyle.muted
                            font.pixelSize: LibraryStyle.typeMetadata
                        }
                    }

                    LibraryButton {
                        objectName: "spokenScripturePreview_" + candidate.modelData.id
                        iconName: "eye"
                        hint: "Preview " + candidate.modelData.reference

                        onClicked: panel.previewSuggestion(candidate.modelData)
                    }

                    LibraryButton {
                        text: "Present"
                        hint: "Present " + candidate.modelData.reference + " to the live deck"

                        onClicked: {
                            if (candidate.modelData.ambiguous)
                                panel.previewSuggestion(candidate.modelData);
                            else if (!panel.controller.presentSuggestion(candidate.modelData.id,
                                                                         panel.composition))
                                panel.host.notify("This suggestion is no longer available.");
                        }
                    }
                }
            }
        }
    }

    Dialog {
        id: passage

        objectName: "spokenScripturePreview"
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(760, parent.width - 40)
        height: Math.min(570, parent.height - 40)
        title: panel.controller.preview.title
        modal: true
        focus: true
        padding: 20

        background: SquircleSurface {
            color: LibraryStyle.panel
            border.color: LibraryStyle.border
            radius: 12
        }
        contentItem: ColumnLayout {
            spacing: 12

            LibraryCaption {
                text: panel.selectedAmbiguous
                      ? "Check this reference: the spoken words or number order need review." :
                        "Review the passage before presenting."
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            ScriptureSessionPreview {
                id: spokenPreview

                controller: panel.controller.preview
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 100
                textAppearance: panel.composition ? panel.host.outputs.compositionTextStyle : ({})
                backgroundOverride: panel.composition && Object.keys(
                                        panel.host.outputs.compositionBackground).length > 0
                                    ? panel.host.outputs.compositionBackground : null
            }

            LibraryCaption {
                text: "Heard: “" + panel.selectedHeard + "”"
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                maximumLineCount: 3
                elide: Text.ElideRight
            }

            RowLayout {
                Layout.fillWidth: true

                LibraryButton {
                    text: "Dismiss"

                    onClicked: {
                        panel.controller.dismiss(panel.selectedId);
                        passage.close();
                    }
                }

                Item {
                    Layout.fillWidth: true
                }

                LibraryButton {
                    text: "Close"

                    onClicked: passage.close()
                }

                LibraryButton {
                    objectName: "spokenScripturePresentPassage"
                    text: "Present passage"
                    iconName: "play"
                    accented: true

                    onClicked: {
                        if (panel.controller.presentSuggestion(panel.selectedId, panel.composition,
                                                               spokenPreview.page))
                            passage.close();
                        else
                            panel.host.notify("This suggestion is no longer available.");
                    }
                }
            }
        }
    }
}
