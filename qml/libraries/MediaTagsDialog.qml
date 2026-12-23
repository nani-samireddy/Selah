pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: dialog

    required property var library
    property var asset: ({})
    property string error: ""

    parent: Overlay.overlay
    width: Math.min(560, parent.width - 32)
    height: content.implicitHeight + 32
    x: (parent.width - width) / 2
    y: (parent.height - height) / 2
    modal: true
    focus: true
    padding: 16
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

    background: SquircleSurface {
        color: LibraryStyle.panel
        border.color: LibraryStyle.border
        radius: 12
    }

    onOpened: {
        error = "";
        tags.reset(asset.tags || []);
    }

    QtObject {
        id: tagAdapter

        readonly property var songTags: dialog.library.tags

        function parseSongTags(value) {
            return dialog.library.parseTags(value);
        }
    }

    ColumnLayout {
        id: content

        width: parent.width
        spacing: 14

        Text {
            text: "Organise media"
            color: LibraryStyle.text
            font.pixelSize: LibraryStyle.typeDialog
        }

        LibraryCaption {
            text: dialog.asset.name || "Media"
            Layout.fillWidth: true
            elide: Text.ElideRight
        }

        SongTagEditor {
            id: tags

            library: tagAdapter
            objectPrefix: "media"
            accessibleLabel: "Media tags, separated by commas"
            Layout.fillWidth: true
        }

        LibraryCaption {
            text: dialog.error || "Use tags such as Worship, Nature, Dark or Christmas."
            Layout.fillWidth: true
            wrapMode: Text.Wrap
        }

        RowLayout {
            Layout.alignment: Qt.AlignRight

            LibraryButton {
                text: "Cancel"

                onClicked: dialog.close()
            }

            LibraryButton {
                objectName: "saveMediaTags"
                text: "Save tags"
                accented: true

                onClicked: {
                    tags.commit();
                    if (dialog.library.setTags(dialog.asset.source, tags.tags))
                        dialog.close();
                    else
                        dialog.error = dialog.library.error;
                }
            }
        }
    }
}
