pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

Item {
    id: indicator

    required property var host
    readonly property bool ready: host.outputs.hasAudienceContent
    readonly property string statusText: host.onAir ? (host.liveBlackout
                                                       ? "Live · Audience blacked out" :
                                                         "Live · Outputs active") : ready
                                                      ? "Ready · Outputs stopped" :
                                                        "Outputs stopped · No content loaded"

    objectName: "onAirIndicator"
    implicitWidth: 18
    implicitHeight: 18
    Accessible.role: Accessible.StaticText
    Accessible.name: statusText
    ToolTip.visible: hover.hovered
    ToolTip.text: statusText

    HoverHandler {
        id: hover
    }

    StudioIcon {
        id: statusIcon

        anchors.centerIn: parent
        width: 15
        height: 15
        tone: indicator.host.onAir ? indicator.host.liveAccent : LibraryStyle.muted
        source: "data:image/svg+xml," + encodeURIComponent(
                    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#cccccc" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">'
                    + (indicator.host.onAir ? indicator.host.liveBlackout
                                              ? '<circle cx="12" cy="12" r="9"/><path d="m6 6 12 12"/>' :
                                                '<circle cx="12" cy="12" r="9"/><circle cx="12" cy="12" r="4" fill="#cccccc" stroke="none"/>' :
                                                indicator.ready
                                                ? '<circle cx="12" cy="12" r="9"/><path d="m8 12 3 3 5-6"/>' :
                                                  '<rect x="5" y="5" width="14" height="14" rx="3"/>')
                    + '</svg>')

        SequentialAnimation on opacity {
            running: indicator.visible && indicator.host.onAir && !indicator.host.liveBlackout &&
                     !InteractionFeedback.reducedMotion
            loops: Animation.Infinite

            onStopped: statusIcon.opacity = 1

            NumberAnimation {
                from: 1
                to: 0.5
                duration: 1200
                easing.type: Easing.InOutSine
            }

            NumberAnimation {
                from: 0.5
                to: 1
                duration: 1200
                easing.type: Easing.InOutSine
            }
        }
    }
}
