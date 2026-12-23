pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

SquircleSurface {
    id: rail

    required property var controller
    property var expanded: ({})
    readonly property var groups: {
        let result = [];
        for (const slide of controller.liveOrder) {
            const key = slide.itemId || "presentation";
            let group = result[result.length - 1];
            if (!group || group.id !== key) {
                group = {
                    id: key,
                    section: slide.section || "",
                    title: slide.itemTitle || "Presentation",
                    quickAddition: !!slide.quickAddition,
                    slides: []
                };
                result.push(group);
            }
            group.slides.push(slide);
        }
        return result;
    }
    readonly property int activeSlide: controller.liveIndex
    readonly property color currentFill: LibraryStyle.dark ? "#23352C" : "#DFEDE4"
    readonly property color currentAccent: LibraryStyle.dark ? "#A6D0B7" : "#316A49"

    signal chosen(int index)
    signal prepareRequested

    function slideLabel(slide, group) {
        const title = slide.title || "";
        const prefix = group.title + " · ";
        if (title.startsWith(prefix))
            return title.slice(prefix.length);
        return title === group.title || !title.length ? "Slide " + (group.slides.findIndex(item
                                                                                           => item.index
                                                                                              === slide.index)
                                                                    + 1) : title;
    }

    function revealCurrent() {
        const group = groups.find(group => group.slides.some(slide => slide.index
                                                                      === controller.liveIndex));
        if (group) {
            let next = Object.assign({}, expanded);
            next[group.id] = true;
            expanded = next;
            Qt.callLater(scrollToCurrent);
        }
    }

    function findSlide(item, index) {
        if (item.objectName === "liveServiceSlide_" + index)
            return item;
        for (const child of item.children || []) {
            const result = findSlide(child, index);
            if (result)
                return result;
        }
        return null;
    }

    function scrollToCurrent() {
        const groupIndex = groups.findIndex(group => group.slides.some(slide => slide.index
                                                                                === controller.liveIndex));
        if (groupIndex < 0)
            return;
        order.positionViewAtIndex(groupIndex, ListView.Contain);
        const row = order.itemAtIndex(groupIndex);
        if (!row)
            return;
        const child = findSlide(row, controller.liveIndex);
        const top = child ? child.mapToItem(order.contentItem, 0, 0).y : row.y;
        const bottom = top + (child ? child.height : row.height);
        if (top < order.contentY)
            order.contentY = top;
        else if (bottom > order.contentY + order.height)
            order.contentY = bottom - order.height;
    }

    objectName: "presentServiceRail"
    color: LibraryStyle.panel
    radius: 10
    border.color: LibraryStyle.divider

    onGroupsChanged: revealCurrent()
    onActiveSlideChanged: revealCurrent()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        RowLayout {
            Text {
                text: "Service order"
                color: LibraryStyle.text
                font.pixelSize: LibraryStyle.typeControl
                Layout.fillWidth: true
            }

            Text {
                text: rail.groups.length + (rail.groups.length === 1 ? " item" : " items")
                color: LibraryStyle.muted
                font.pixelSize: LibraryStyle.typeMetadata
            }
        }

        CueViewToggle {
            id: serviceView

            category: "Present/ServiceCueView"
            namePrefix: "service"
            defaultMode: "list"

            onViewModeChanged: Qt.callLater(rail.scrollToCurrent)
        }

        ListView {
            id: order

            objectName: "liveServiceOrder"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: rail.groups
            currentIndex: rail.groups.findIndex(group => group.slides.some(slide => slide.index
                                                                                    === rail.controller.liveIndex))

            ScrollBar.vertical: ScrollBar {
            }
            delegate: Column {
                id: groupRow

                required property var modelData
                required property int index
                readonly property bool startsSection: modelData.section.length > 0 && (index === 0
                                                                                       || rail.groups[index
                                                                                                      - 1].section
                                                                                       !== modelData.section)
                readonly property bool opened: !!rail.expanded[modelData.id]
                readonly property bool containsLive: modelData.slides.some(slide => slide.index
                                                                                    === rail.controller.liveIndex)

                objectName: "liveServiceGroup_" + modelData.id
                width: order.width - 6
                spacing: 0

                Text {
                    visible: groupRow.startsSection
                    text: groupRow.modelData.section
                    color: LibraryStyle.muted
                    font.pixelSize: LibraryStyle.typeMetadata
                    font.weight: Font.Medium
                    width: parent.width
                    elide: Text.ElideRight
                    topPadding: 6
                    bottomPadding: 6
                }

                ItemDelegate {
                    id: groupToggle

                    objectName: "liveServiceToggle_" + groupRow.modelData.id
                    width: groupRow.width
                    height: Math.max(36, groupTitle.implicitHeight + 14)
                    padding: 6
                    focusPolicy: Qt.StrongFocus
                    Accessible.role: Accessible.Button
                    Accessible.checkable: true
                    Accessible.checked: groupRow.opened
                    Accessible.name: (groupRow.opened ? "Collapse " : "Expand ")
                                     + groupRow.modelData.title + ", "
                                     + groupRow.modelData.slides.length + " slides" + (
                                         groupRow.modelData.quickAddition ? ", Quick addition" : "")

                    background: Rectangle {
                        radius: 6
                        color: groupRow.containsLive ? LibraryStyle.hover : groupToggle.hovered
                                                       ? LibraryStyle.field : "transparent"
                        border.width: groupToggle.visualFocus ? 1 : 0
                        border.color: LibraryStyle.focus
                    }
                    contentItem: RowLayout {
                        spacing: 6

                        StudioIcon {
                            name: groupRow.opened ? "chevron-down" : "chevron-right"
                        }

                        Text {
                            id: groupTitle

                            text: groupRow.modelData.title
                            font.weight: Font.Medium
                            color: LibraryStyle.text
                            font.pixelSize: LibraryStyle.typeMetadata
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        StudioIcon {
                            visible: groupRow.modelData.quickAddition
                            name: "plus"
                            width: 12
                            height: 12
                            tone: LibraryStyle.muted
                        }

                        Text {
                            text: (groupRow.containsLive ? (groupRow.modelData.slides.findIndex(
                                                                slide => slide.index
                                                                         === rail.controller.liveIndex)
                                                            + 1) + " / " : "")
                                  + groupRow.modelData.slides.length
                            ToolTip.visible: countHover.hovered
                            ToolTip.text: groupRow.modelData.slides.length + " slides" + (
                                              groupRow.modelData.quickAddition
                                              ? " · Quick addition" : "")
                            color: groupRow.containsLive ? rail.currentAccent : LibraryStyle.muted
                            font.pixelSize: LibraryStyle.typeMetadata

                            HoverHandler {
                                id: countHover
                            }
                        }
                    }

                    Accessible.onPressAction: clicked()
                    onClicked: {
                        let next = Object.assign({}, rail.expanded);
                        next[groupRow.modelData.id] = !groupRow.opened;
                        rail.expanded = next;
                    }
                }

                Grid {
                    id: slideTiles

                    width: groupRow.width - 12
                    x: 12
                    columns: serviceView.viewMode === "grid" ? 2 : 1
                    spacing: 4

                    Repeater {
                        model: groupRow.opened ? groupRow.modelData.slides : []

                        CompositionCue {
                            id: child

                            required property var modelData
                            required property int index

                            objectName: "liveServiceSlide_" + modelData.index
                            width: (slideTiles.width - (slideTiles.columns - 1)
                                    * slideTiles.spacing) / slideTiles.columns
                            height: listMode ? 84 : width * 9 / 16 + 42
                            listMode: serviceView.viewMode === "list"
                            compactList: true
                            title: String(index + 1).padStart(2, "0") + " · " + rail.slideLabel(modelData,
                                                                                                groupRow.modelData)
                            slide: modelData.slide || ({})
                            current: modelData.index === rail.controller.liveIndex
                            previewActive: {
                                const scroll = order.contentY;
                                const top = child.mapToItem(order.contentItem, 0, 0).y;
                                return top + child.height >= scroll && top <= scroll + order.height;
                            }
                            Accessible.name: "Present slide " + (modelData.index + 1) + ": "
                                             + modelData.title

                            onClicked: rail.chosen(modelData.index)
                        }
                    }
                }
            }

            onCurrentIndexChanged: Qt.callLater(rail.scrollToCurrent)

            Text {
                anchors.centerIn: parent
                width: parent.width - 16
                visible: !rail.controller.liveCount
                text: "No program is loaded.\nChoose a program to begin."
                color: LibraryStyle.muted
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: LibraryStyle.typeMetadata
                wrapMode: Text.Wrap
            }
        }

        LibraryButton {
            text: "Programs"
            iconName: "list-ordered"
            Layout.fillWidth: true

            onClicked: rail.prepareRequested()
        }
    }
}
