pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: present

    required property var host
    readonly property bool quickAddOpen: quickDialog.opened || compositionOutputs.opened
                                         || listeningPanel.settingsOpen || standbyPopup.opened
                                         || compositionPanel.textPresetEditorOpen || (
                                             compositionSection === "scripture" && visible)
    property var controller: host.outputs
    readonly property bool controlHasFocus: {
        let item = host.activeFocusItem;
        return !!item && (item.pressed !== undefined || item.cursorPosition !== undefined
                          || item.currentIndex !== undefined);
    }
    property bool canNavigate: visible && !host.settingsOpen && !controlHasFocus
                               && controller.liveCount > 0
    property string presentationMode: "slides"
    readonly property string compositionSection: presentationMode === "scripture" ? "scripture" :
                                                                                    "slides"

    function openOutputControls(section = "displays") {
        compositionOutputControls.section = section;
        compositionOutputs.open();
    }

    function navigate(delta) {
        const target = controller.liveIndex + delta;
        if (target < 0 || target >= controller.liveCount)
            return;
        controller.compositionEnabled = presentationMode !== "slides";
        controller.advance(delta);
        forceActiveFocus();
    }

    objectName: "presentWorkspace"

    QuickAddDialog {
        id: quickDialog

        host: present.host
        parent: Overlay.overlay
    }

    Popup {
        id: standbyPopup

        objectName: "dockStandbyMediaSettings"
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(460, parent.width - 40)
        height: Math.min(standbyContent.implicitHeight + 32, parent.height - 40)
        modal: true
        focus: true
        padding: 16

        background: SquircleSurface {
            radius: 12
            color: LibraryStyle.panel
            border.color: LibraryStyle.border
        }
        contentItem: ColumnLayout {
            id: standbyContent

            spacing: 10

            PresentImagePanel {
                controller: present.controller
                Layout.fillWidth: true
            }

            LibraryButton {
                text: "Close"
                Layout.alignment: Qt.AlignRight

                onClicked: standbyPopup.close()
            }
        }
    }

    Popup {
        id: compositionOutputs

        objectName: "compositionOutputSettings"
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(880, parent.width - 40)
        height: Math.min(660, parent.height - 40)
        modal: true
        focus: true
        padding: 20

        background: SquircleSurface {
            radius: 16
            color: LibraryStyle.panel
            border.color: LibraryStyle.border
            border.width: 1
        }
        contentItem: ColumnLayout {
            spacing: 16

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "Outputs & stage"
                    color: LibraryStyle.text
                    font.pixelSize: LibraryStyle.typeDialog
                    Layout.fillWidth: true
                }

                StudioButton {
                    text: "Close"

                    onClicked: compositionOutputs.close()
                }
            }

            ScrollView {
                id: outputSettingsScroll

                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                contentWidth: availableWidth

                ColumnLayout {
                    width: outputSettingsScroll.availableWidth
                    spacing: 16

                    OutputControls {
                        id: compositionOutputControls

                        Layout.fillWidth: true
                        controller: present.controller

                        onRemoteRequested: {
                            compositionOutputs.close();
                            present.host.showRemote();
                        }
                        onBroadcastRequested: {
                            compositionOutputs.close();
                            present.host.showNdi();
                        }
                    }
                }
            }
        }
    }

    Shortcut {
        sequence: Qt.platform.os === "osx" ? "Meta+K" : "Ctrl+K"
        enabled: present.visible && !present.host.settingsOpen

        onActivated: quickDialog.open()
    }

    Shortcut {
        sequence: "Right"
        enabled: present.canNavigate

        onActivated: present.navigate(1)
    }

    Shortcut {
        sequence: "Space"
        enabled: present.canNavigate

        onActivated: present.navigate(1)
    }

    Shortcut {
        sequence: "Left"
        enabled: present.canNavigate

        onActivated: present.navigate(-1)
    }

    Shortcut {
        sequence: "Home"
        enabled: present.canNavigate

        onActivated: present.navigate(-present.controller.liveIndex)
    }

    Shortcut {
        sequence: "End"
        enabled: present.canNavigate

        onActivated: present.navigate(present.controller.liveCount - 1
                                      - present.controller.liveIndex)
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        SquircleSurface {
            visible: present.host.recovery.available
            Layout.fillWidth: true
            implicitHeight: recoveryContent.implicitHeight + 24
            color: LibraryStyle.field
            border.color: LibraryStyle.border
            radius: 10

            RowLayout {
                id: recoveryContent

                anchors.fill: parent
                anchors.margins: 12

                ColumnLayout {
                    Layout.fillWidth: true

                    Text {
                        text: "Recover interrupted session?"
                        color: LibraryStyle.text
                        font.weight: Font.Medium
                    }

                    Text {
                        text: present.host.recovery.summary
                              + "\nOutputs stay off until you start them."
                        color: LibraryStyle.muted
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                        font.pixelSize: LibraryStyle.typeMetadata
                    }
                }

                LibraryButton {
                    text: "Discard"

                    onClicked: present.host.recovery.discard()
                }

                LibraryButton {
                    text: "Restore session"
                    accented: true

                    onClicked: present.host.recovery.recover()
                }
            }
        }

        Text {
            visible: present.host.recovery.status.length > 0
            text: present.host.recovery.status
            color: LibraryStyle.muted
            wrapMode: Text.Wrap
            Layout.fillWidth: true
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            PresentProgramPicker {
                id: programPicker

                host: present.host
                Layout.preferredWidth: 340
                Layout.maximumWidth: 400
            }

            LibraryTabs {
                objectName: "presentationModeSelector"
                options: [
                    {
                        text: "Slides",
                        value: "slides"
                    },
                    {
                        text: "Live composition",
                        value: "composition"
                    },
                    {
                        text: "Scripture",
                        value: "scripture"
                    }
                ]
                currentValue: present.presentationMode

                onChosen: value => present.presentationMode = value
            }

            Item {
                Layout.fillWidth: true
            }

            StudioButton {
                objectName: "quickAddOpenButton"
                text: "Quick Add"
                iconName: "plus"
                accented: true
                hint: Qt.platform.os === "osx" ? "Quick Add (⌘K)" : "Quick Add (Ctrl+K)"

                onClicked: quickDialog.open()
            }

            StudioButton {
                objectName: "presentAudiencePreviewButton"
                text: present.controller.audiencePreviewOpen ? "Close audience preview" :
                                                               "Audience preview"
                iconName: present.controller.audiencePreviewOpen ? "x" : "monitor-play"
                selected: present.controller.audiencePreviewOpen
                enabled: present.controller.audiencePreviewOpen
                         || present.controller.hasAudienceContent

                onClicked: present.controller.audiencePreviewOpen ? present.controller.stop(
                                                                        "audience") :
                                                                    present.controller.preview(
                                                                        "audience")
            }
        }

        ScriptureListeningPanel {
            id: listeningPanel

            host: present.host
            composition: present.presentationMode !== "slides"
            Layout.fillWidth: true
        }

        LiveCompositionPanel {
            id: compositionPanel

            host: present.host
            mode: present.presentationMode
            section: present.compositionSection
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0

            onSectionRequested: section => present.presentationMode = section === "scripture"
                                           ? "scripture" : "composition"
        }

        Text {
            Layout.fillWidth: true
            visible: present.controller.audienceBlack || present.controller.textCleared
                     || present.controller.defaultImageShowing
            text: present.controller.audienceBlack
                  ? "Audience is blacked out. Restore it when you’re ready." :
                    present.controller.defaultImageShowing
                    ? "Standby media is showing · Resume returns to the same program slide." :
                      "Audience text is cleared. Background media continues."
            color: LibraryStyle.dark ? "#D4B993" : "#7D572A"
            font.pixelSize: LibraryStyle.typeMetadata
            wrapMode: Text.Wrap
        }

        PresentTransport {
            controller: present.controller
            presenting: present.host.presentationRunning
            canStart: present.controller.hasAudienceContent
                      || present.host.programs.programs.length > 0
            Layout.fillWidth: true

            onStandbyRequested: standbyPopup.open()
            onStopRequested: present.host.stopPresenting()
            onStartRequested: {
                if (!present.controller.hasAudienceContent && !programPicker.loadSelection())
                    return;
                present.host.startPresenting();
            }
            onNavigate: delta => present.navigate(delta)
            onOutputsRequested: present.host.showOutputs()
        }
    }
}
