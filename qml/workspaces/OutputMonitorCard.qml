pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    id: monitor

    required property var host
    property string role: "stage"
    readonly property bool ndi: role === "ndi"
    readonly property bool running: ndi ? host.ndi.active : host.outputs.stageEnabled

    objectName: ndi ? "ndiOutputMonitor" : "stageOutputMonitor"
    spacing: 6

    RowLayout {
        Text {
            text: monitor.ndi ? "NDI" : "STAGE"
            color: LibraryStyle.text
            font.pixelSize: LibraryStyle.typeMetadata
            font.letterSpacing: 1
            Layout.fillWidth: true
        }

        Text {
            text: monitor.ndi ? (monitor.running ? (monitor.host.ndi.diagnostic ? "Capture" : "Live") :
                                                   "Off") : monitor.host.outputs.stageBlack
                                ? "Blackout" : monitor.running ? "On" : "Off"
            color: monitor.running ? (LibraryStyle.dark ? "#A6D0B7" : "#316A49") :
                                     LibraryStyle.muted

            font.pixelSize: LibraryStyle.typeMetadata
        }
    }

    Rectangle {
        id: frame

        objectName: monitor.ndi ? "ndiMonitorFrame" : "stageMonitorFrame"
        Layout.fillWidth: true
        Layout.preferredHeight: width * 9 / 16
        color: "#090909"
        border.color: LibraryStyle.border
        clip: true

        TransparencyGrid {
            anchors.fill: parent
            visible: monitor.ndi && monitor.host.ndi.overlayOnly
        }

        Loader {
            active: !monitor.ndi && monitor.visible

            sourceComponent: Component {
                StageView {
                    controller: monitor.host.outputs
                    scale: frame.width / 1920
                    transformOrigin: Item.TopLeft
                }
            }
        }

        Image {
            objectName: monitor.ndi ? "ndiSenderFramePreview" : ""
            anchors.fill: parent
            visible: monitor.ndi && monitor.host.ndi.active && monitor.host.ndi.framesCaptured > 0
            source: visible ? "image://ndi-preview/frame/" + monitor.host.ndi.framesCaptured : ""
            sourceSize.width: Math.max(1, Math.ceil(width * Screen.devicePixelRatio))
            sourceSize.height: Math.max(1, Math.ceil(height * Screen.devicePixelRatio))
            asynchronous: false
            cache: false
            fillMode: Image.PreserveAspectFit
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            visible: !monitor.ndi && monitor.host.outputs.stageBlack
        }
    }
}
