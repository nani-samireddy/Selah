pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

Item {
    id: transport

    required property var controller
    required property bool presenting
    property bool canStart: controller.hasAudienceContent
    readonly property bool compact: width < 1150

    signal navigate(int delta)
    signal outputsRequested
    signal stopRequested
    signal startRequested
    signal standbyRequested

    objectName: "presentTransport"
    implicitHeight: 68

    SquircleSurface {
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width, transport.controller.canResumeProgram ? 1280 : 1200)
        height: parent.height
        color: LibraryStyle.panel
        radius: 16
        border.color: LibraryStyle.border

        RowLayout {
            anchors.fill: parent
            anchors.margins: 10
            spacing: 10

            ControlGroup {
                TransportButton {
                    objectName: "outputPreviousButton"
                    iconName: "chevron-left"
                    implicitWidth: 36
                    hint: "Previous slide · Left arrow"
                    enabled: transport.controller.liveIndex > 0

                    onClicked: transport.navigate(-1)
                }

                Text {
                    text: transport.controller.liveCount ? (transport.controller.liveIndex + 1)
                                                           + " / " + transport.controller.liveCount :
                                                           "— / —"
                    color: LibraryStyle.text
                    font.pixelSize: LibraryStyle.typeMetadata
                    font.weight: Font.Medium
                    horizontalAlignment: Text.AlignHCenter
                    width: 64
                    height: 36
                    verticalAlignment: Text.AlignVCenter
                    Accessible.name: "Current slide " + text
                }

                TransportButton {
                    objectName: "outputNextButton"
                    text: "Next slide"
                    iconName: "chevron-right"
                    accented: true
                    implicitWidth: 108
                    enabled: transport.controller.liveIndex >= 0 && transport.controller.liveIndex
                             < transport.controller.liveCount - 1
                    hint: "Next slide · Right arrow or Space"

                    onClicked: transport.navigate(1)
                }
            }

            Item {
                Layout.fillWidth: true
            }

            TransportButton {
                objectName: "resumeProgramButton"
                text: "Resume program"
                iconName: "undo-2"
                visible: transport.controller.canResumeProgram
                accented: true
                hint: "Return to the original program"

                onClicked: transport.controller.resumeProgram()
            }

            ControlGroup {
                TransportButton {
                    objectName: "outputPlayButton"
                    iconName: transport.controller.playing ? "pause" : "play"
                    implicitWidth: 36
                    selected: !transport.controller.playing
                    hint: transport.controller.playing ? "Pause media" : "Play media"
                    enabled: transport.controller.hasAudienceContent &&
                             !transport.controller.defaultImageShowing

                    onClicked: transport.controller.playing = !transport.controller.playing
                }

                TransportButton {
                    objectName: "outputAudioButton"
                    text: transport.controller.audioEnabled ? "Sound on" : "Muted"
                    iconName: transport.controller.audioEnabled ? "volume-2" : "volume-x"
                    checked: transport.controller.audioEnabled
                    accented: checked
                    implicitWidth: 90
                    hint: transport.controller.audioEnabled ? "Mute presentation audio" :
                                                              "Enable presentation audio"

                    onClicked: transport.controller.audioEnabled =
                               !transport.controller.audioEnabled
                }
            }

            ControlGroup {
                TransportButton {
                    objectName: "transportStandbyMediaButton"
                    text: transport.compact ? "" : transport.controller.defaultImageShowing ? (
                                                                                                  transport.controller.liveCount
                                                                                                  ? "Resume slides" :
                                                                                                    "Hide standby") :
                                                                                              "Standby media"
                    iconName: transport.controller.defaultImageShowing ? "undo-2" : "image"
                    implicitWidth: transport.compact ? 36 : 120
                    checked: transport.controller.defaultImageShowing
                    accented: checked
                    enabled: !transport.controller.importingStandbyMedia
                    hint: !transport.controller.defaultImageAvailable
                          ? "Choose a standby image or video" :
                            transport.controller.defaultImageShowing
                            ? "Hide standby media and return to the current slide" :
                              "Show standby media · Right-click to change media"

                    onClicked: {
                        if (transport.controller.defaultImageAvailable
                                || transport.controller.defaultImageShowing)
                            transport.controller.showDefaultImage(
                                        !transport.controller.defaultImageShowing);
                        else
                            transport.standbyRequested();
                    }
                    onPressAndHold: transport.standbyRequested()

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton

                        onClicked: transport.standbyRequested()
                    }
                }

                TransportButton {
                    objectName: "outputClearTextButton"
                    text: transport.controller.textCleared ? "Show text" : "Clear text"
                    iconName: "type"
                    checked: transport.controller.textCleared
                    accented: checked
                    implicitWidth: 100
                    enabled: transport.controller.liveCount > 0 &&
                             !transport.controller.defaultImageShowing
                    hint: transport.controller.textCleared ? "Restore lyrics and text" :
                                                             "Hide text · Keep the background playing"

                    onClicked: transport.controller.clearText(!transport.controller.textCleared)
                }

                TransportButton {
                    objectName: "outputAudienceBlackout"
                    text: transport.controller.audienceBlack ? "Restore output" : "Blackout"
                    iconName: transport.controller.audienceBlack ? "eye" : "eye-off"
                    checked: transport.controller.audienceBlack
                    accented: checked
                    implicitWidth: transport.controller.audienceBlack ? 126 : 100
                    enabled: transport.controller.hasAudienceContent
                    hint: transport.controller.audienceBlack ? "Restore the audience output" :
                                                               "Black out the audience output · Keep the session loaded"

                    onClicked: transport.controller.blackout("audience",
                                                             !transport.controller.audienceBlack)
                }
            }

            TransportButton {
                objectName: "transportOutputSettings"
                iconName: "settings-2"
                implicitWidth: 36
                hint: "Output settings"

                onClicked: transport.outputsRequested()
            }

            Rectangle {
                implicitWidth: 1
                implicitHeight: 28
                color: LibraryStyle.border
                Layout.leftMargin: 2
                Layout.rightMargin: 2
            }

            TransportButton {
                objectName: "stopPresentingButton"
                text: transport.presenting ? "Stop presenting" : "Start presenting"
                iconName: transport.presenting ? "square" : "play"
                destructive: transport.presenting
                accented: !transport.presenting
                enabled: transport.presenting || transport.canStart
                implicitWidth: 156
                hint: transport.presenting ? "Stop audience, stage and NDI outputs" :
                                             "Start presenting from the selected cue"

                onClicked: transport.presenting ? transport.stopRequested() :
                                                  transport.startRequested()
            }
        }
    }

    component ControlGroup: SquircleSurface {
        default property alias controls: groupRow.data

        implicitWidth: groupRow.implicitWidth + 8
        implicitHeight: 44
        radius: 10
        color: LibraryStyle.field

        data: Row {
            id: groupRow

            anchors.centerIn: parent
            spacing: 2
        }
    }
    component TransportButton: StudioButton {
        implicitHeight: 36
        labelFontSize: LibraryStyle.typeMetadata
        highContrast: true
        quiet: !accented && !destructive
    }
}
