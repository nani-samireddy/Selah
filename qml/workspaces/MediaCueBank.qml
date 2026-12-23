pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ListView {
    id: bank

    property var assets: []
    property var currentSources: []
    readonly property string currentSourceKey: currentSources.join("\n")
    property string tagSelection: ""
    property real minimumCardWidth: 136
    property bool compact: false
    property var expanded: ({})
    property string preferredGroup: ""
    readonly property real cellWidth: width / Math.max(2, Math.floor(width / minimumCardWidth))
    readonly property real cellHeight: cellWidth * 9 / 16 + (compact ? 36 : 46)
    readonly property var groups: {
        let result = [];
        for (const asset of assets) {
            const tags = asset.tags || [];
            const memberships = tagSelection.startsWith("tag:") ? [tagSelection.slice(4)] :
                                                                  tags.length ? tags : [""];
            for (const tag of memberships) {
                const key = tag ? "tag:" + tag.toLocaleLowerCase() : "untagged";
                let group = result.find(item => item.id === key);
                if (!group) {
                    group = {
                        id: key,
                        title: tag || "Untagged",
                        assets: []
                    };
                    result.push(group);
                }
                if (!group.assets.some(item => item.source === asset.source))
                    group.assets.push(asset);
            }
        }
        result.sort((a, b) => a.id === "untagged" ? 1 : b.id === "untagged" ? -1 :
                                                                              a.title.toLocaleLowerCase(
                                                                                  ).localeCompare(
                                                                                  b.title.toLocaleLowerCase(
                                                                                      )));
        return result;
    }

    signal chosen(var asset)

    function revealCurrent() {
        const containsCurrent = group => group.assets.some(asset => currentSources.includes(
                                                                        asset.source));
        let index = groups.findIndex(group => group.id === preferredGroup && containsCurrent(
                                                  group));


        if (index < 0)
            index = groups.findIndex(containsCurrent);
        if (index >= 0)
            positionViewAtIndex(index, ListView.Contain);
    }

    clip: true
    spacing: 12
    model: groups

    ScrollBar.vertical: ScrollBar {
    }
    delegate: Column {
        id: section

        required property var modelData
        readonly property bool opened: bank.expanded[modelData.id] !== false
        readonly property bool containsCurrent: modelData.assets.some(asset
                                                                      => bank.currentSources.includes(
                                                                             asset.source))

        width: bank.width
        spacing: 4
        objectName: "compositionBackgroundGroup_" + modelData.id

        ItemDelegate {
            id: toggle

            objectName: "compositionBackgroundToggle_" + section.modelData.id
            width: parent.width - 8
            height: 26
            padding: 6
            hoverEnabled: true
            focusPolicy: Qt.StrongFocus
            Accessible.role: Accessible.Button
            Accessible.checkable: true
            Accessible.checked: section.opened
            Accessible.name: (section.opened ? "Collapse " : "Expand ") + section.modelData.title
                             + ", " + section.modelData.assets.length + " media items"

            background: Rectangle {
                radius: 5
                color: toggle.hovered || section.containsCurrent ? LibraryStyle.hover :
                                                                   "transparent"
                border.color: toggle.visualFocus ? LibraryStyle.focus : "transparent"
            }
            contentItem: RowLayout {
                spacing: 8

                StudioIcon {
                    name: section.opened ? "chevron-down" : "chevron-right"
                    tone: LibraryStyle.muted
                    width: 14
                    height: 14
                }

                Text {
                    objectName: "compositionBackgroundHeading_" + section.modelData.id
                    text: section.modelData.title
                    color: LibraryStyle.text
                    font.pixelSize: LibraryStyle.typeControl
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: section.modelData.assets.length
                    color: LibraryStyle.muted
                    font.pixelSize: LibraryStyle.typeMetadata
                }
            }

            onClicked: {
                let next = Object.assign({}, bank.expanded);
                next[section.modelData.id] = !section.opened;
                bank.expanded = next;
            }
        }

        Grid {
            width: parent.width
            visible: section.opened
            height: visible ? implicitHeight : 0
            columns: Math.max(2, Math.round(width / bank.cellWidth))
            spacing: 8

            Repeater {
                model: section.opened ? section.modelData.assets : []

                CompositionCue {
                    required property var modelData

                    objectName: "compositionBackground_" + modelData.name
                    width: bank.cellWidth - 8
                    height: bank.cellHeight - 8
                    mediaCue: true
                    title: modelData.name
                    subtitle: bank.compact ? "" : modelData.kind === "video" ? "Video" : "Image"
                    thumbnail: modelData.thumbnail || ""
                    current: bank.currentSources.includes(modelData.source)

                    onClicked: {
                        bank.preferredGroup = section.modelData.id;
                        bank.chosen(modelData);
                    }
                }
            }
        }
    }

    onVisibleChanged: if (visible)
                          Qt.callLater(revealCurrent)
    onCurrentSourceKeyChanged: Qt.callLater(revealCurrent)

    Text {
        anchors.centerIn: parent
        width: parent.width - 20
        visible: bank.assets.length === 0
        text: "No matching backgrounds. Try another tag or search, or import media."
        color: LibraryStyle.muted
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
    }
}
