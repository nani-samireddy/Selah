pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ItemDelegate {
    id: cue

    property var slide: ({})
    property string thumbnail: ""
    property string title: ""
    property string subtitle: ""
    property bool current: false
    property bool mediaCue: false
    property bool listMode: false
    property bool compactList: false
    property bool previewActive: true
    property bool textOnlyPreview: false
    property var textAppearance: ({})
    readonly property string excerpt: (slide.elements || []).filter(layer => layer.kind === "text"
                                                                             && layer.visible
                                                                             !== false).map(layer
                                                                                            => layer.text
                                                                                               || "").filter(
                                          text => text.length).join("\n")

    padding: 5
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    Accessible.role: Accessible.Button
    Accessible.name: (current ? "Current cue: " : "Take cue: ") + title
    Accessible.selected: current
    ToolTip.visible: hovered
    ToolTip.text: title
    ToolTip.delay: 600

    background: SquircleSurface {
        color: cue.current ? (LibraryStyle.dark ? "#263F33" : "#DFEDE4") : cue.hovered
                             ? LibraryStyle.hover : LibraryStyle.field
        border.color: cue.current ? LibraryStyle.dark ? "#A6D0B7" : "#316A49" : cue.visualFocus
                                                        ? LibraryStyle.focus : LibraryStyle.border
        border.width: cue.current || cue.visualFocus ? 2 : 1
        radius: 7
    }
    contentItem: GridLayout {
        columns: cue.listMode ? 2 : 1
        rowSpacing: 4
        columnSpacing: 10

        Rectangle {
            Layout.row: 0
            Layout.column: 0
            Layout.rowSpan: cue.listMode ? 3 : 1
            Layout.preferredWidth: cue.listMode ? cue.availableHeight * 16 / 9 : -1
            Layout.preferredHeight: cue.listMode ? -1 : width * 9 / 16
            Layout.fillWidth: !cue.listMode
            Layout.fillHeight: cue.listMode
            Layout.alignment: Qt.AlignVCenter
            color: "#000000"
            clip: true

            Loader {
                anchors.fill: parent
                active: cue.previewActive && !cue.mediaCue

                sourceComponent: Component {
                    Item {
                        width: parent.width
                        height: width * 9 / 16
                        anchors.centerIn: parent
                        visible: !cue.mediaCue

                        SlideRenderer {
                            objectName: "cueSlidePreview"
                            textOnly: cue.textOnlyPreview
                            transparentBackground: cue.textOnlyPreview
                            textAppearance: cue.textOnlyPreview ? Object.assign({},
                                                                                cue.textAppearance,
                                                                                {
                                                                                    readabilityDim:
                                                                                    0
                                                                                }) : cue.textAppearance
                            elements: cue.slide.elements || []
                            backgroundFill: cue.slide.backgroundFill || ({})
                            backgroundColor: cue.slide.background || "#000000"
                            ambientOpacity: cue.slide.ambientOpacity === undefined ? 0 :
                                                                                     cue.slide.ambientOpacity
                            scale: parent.width / 1920
                            transformOrigin: Item.TopLeft
                            videoEnabled: false
                            decodeAudio: false
                            showErrors: false
                        }
                    }
                }
            }

            Image {
                visible: cue.mediaCue
                anchors.fill: parent
                source: cue.thumbnail
                asynchronous: true
                mipmap: true
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: Math.ceil(width * Screen.devicePixelRatio)
            }

            StudioIcon {
                visible: cue.mediaCue && !cue.thumbnail
                anchors.centerIn: parent
                name: "image"
                tone: LibraryStyle.text
            }
        }

        Text {
            Layout.row: cue.listMode ? 0 : 1
            Layout.column: cue.listMode ? 1 : 0
            text: cue.title
            color: LibraryStyle.text
            font.pixelSize: LibraryStyle.typeMetadata
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Text {
            Layout.row: 1
            Layout.column: 1
            visible: cue.listMode
            text: cue.excerpt
            textFormat: Text.PlainText
            color: LibraryStyle.text
            font.pixelSize: cue.compactList ? 11 : 13
            wrapMode: Text.Wrap
            maximumLineCount: cue.compactList ? 2 : 3
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Text {
            Layout.row: 2
            Layout.column: cue.listMode ? 1 : 0
            visible: cue.subtitle.length > 0
            text: cue.subtitle
            color: LibraryStyle.muted
            font.pixelSize: LibraryStyle.typeMetadata
            elide: Text.ElideRight
            Layout.fillWidth: true
        }
    }

    Accessible.onPressAction: clicked()
}
