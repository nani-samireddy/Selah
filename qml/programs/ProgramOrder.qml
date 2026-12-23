pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ColumnLayout {
    id: orderPane

    required property var programView

    Layout.preferredWidth: 306
    Layout.maximumWidth: 330
    Layout.minimumWidth: 296
    Layout.fillHeight: true
    spacing: 10

    RowLayout {
        spacing: 4

        Text {
            text: "SERVICE ORDER"
            font.pixelSize: LibraryStyle.typeMetadata
            font.letterSpacing: 1
            color: LibraryStyle.tone("#888888")
            Layout.fillWidth: true
        }

        LibraryButton {
            implicitWidth: 28
            iconName: "chevron-up"
            hint: "Move item up"
            enabled: orderPane.programView.store.selected > 0

            onClicked: {
                orderPane.programView.flushItem();
                orderPane.programView.store.moveItem(-1);
            }
        }

        LibraryButton {
            implicitWidth: 28
            iconName: "chevron-down"
            hint: "Move item down"
            enabled: orderPane.programView.store.selected >= 0
                     && orderPane.programView.store.selected
                     < orderPane.programView.store.items.length - 1

            onClicked: {
                orderPane.programView.flushItem();
                orderPane.programView.store.moveItem(1);
            }
        }

        LibraryButton {
            implicitWidth: 28
            iconName: "trash-2"
            hint: "Remove item"
            enabled: orderPane.programView.store.selected >= 0

            onClicked: {
                orderPane.programView.flushItem();
                orderPane.programView.store.removeSelected();
            }
        }

        StudioButton {
            id: addButton

            objectName: "programAddItemButton"
            text: "Add item"
            iconName: "plus"
            enabled: orderPane.programView.store.id.length > 0

            onClicked: {
                orderPane.programView.flushItem();
                addMenu.popup(addButton, addButton.width - addMenu.width, addButton.height + 6);
            }
        }

        ProgramAddMenu {
            id: addMenu

            programView: orderPane.programView
        }
    }

    ProgramSections {
        Layout.fillWidth: true
        programView: orderPane.programView
    }

    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

        ListView {
            id: orderList

            objectName: "programOrder"
            anchors.fill: parent
            spacing: 4
            clip: true
            cacheBuffer: orderDrag.dragging ? contentHeight : 300
            model: orderPane.programView.store.items

            ScrollBar.vertical: ScrollBar {
            }
            delegate: ItemDelegate {
                id: orderItem

                required property var modelData
                required property int index
                readonly property string sectionName: modelData.section || ""
                readonly property bool startsSection: sectionName.length > 0 && (index === 0 || (
                                                                                     orderPane.programView.store.items[index
                                                                                                                       - 1].section
                                                                                     || "")
                                                                                 !== sectionName)
                property bool isLive: modelData.id === orderPane.programView.store.liveItemId

                width: ListView.view.width - 8
                // Size rows to their two text lines, including Indian-script font metrics.
                height: Math.max(48, itemCopy.implicitHeight + topPadding + bottomPadding)
                leftPadding: 12
                rightPadding: 12
                topPadding: startsSection ? 34 : 8
                bottomPadding: 8
                opacity: orderDrag.dragging && orderDrag.sourceId === modelData.id ? 0.35 : 1
                Accessible.role: Accessible.Button
                Accessible.selected: index === orderPane.programView.store.selected
                Accessible.name: (orderItem.index + 1) + ". " + orderItem.modelData.title

                background: SquircleSurface {
                    y: orderItem.startsSection ? 26 : 0
                    height: orderItem.height - y
                    color: orderItem.index === orderPane.programView.store.selected
                           ? LibraryStyle.tone("#303030") : orderItem.hovered ? LibraryStyle.tone(
                                                                                    "#242424") :
                                                                                LibraryStyle.tone(
                                                                                    "#202020")
                    radius: 7
                    border.color: orderItem.isLive ? "#7BA88D" : LibraryStyle.tone("#333333")
                }
                contentItem: Row {
                    spacing: 10

                    Item {
                        width: 36
                        height: orderItem.availableHeight

                        StudioIcon {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            name: "grip-vertical"
                            width: 11
                            height: 16
                            tone: reorderHandle.containsMouse ? LibraryStyle.tone("#CCCCCC") :
                                                                LibraryStyle.tone("#777777")
                        }

                        Text {
                            x: 13
                            width: 20
                            anchors.verticalCenter: parent.verticalCenter
                            horizontalAlignment: Text.AlignHCenter
                            text: (orderItem.index + 1).toString().padStart(2, "0")
                            color: orderItem.isLive ? "#ABD3BC" : LibraryStyle.tone("#777777")
                            font.pixelSize: LibraryStyle.typeMetadata
                        }

                        MouseArea {
                            id: reorderHandle

                            anchors.fill: parent
                            hoverEnabled: true
                            preventStealing: true
                            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                            ToolTip.visible: containsMouse && !pressed
                            ToolTip.text: "Drag to reorder"
                            ToolTip.delay: 500

                            onPressed: mouse => orderDrag.arm(orderItem.index, mapToItem(orderList,
                                                                                         mouse.x, mouse.y))
                            onPositionChanged: mouse => {
                                if (pressed)
                                    orderDrag.update(mapToItem(orderList, mouse.x, mouse.y));
                            }
                            onReleased: {
                                if (orderDrag.sourceId.length && !orderDrag.finish())
                                    orderPane.programView.select(orderItem.index);
                            }
                            onCanceled: orderDrag.cancel()
                        }
                    }

                    Column {
                        id: itemCopy

                        width: parent.width - 46
                        spacing: 4

                        Text {
                            width: parent.width
                            text: orderItem.modelData.title
                            color: LibraryStyle.tone("#DDDDDD")
                            font.pixelSize: LibraryStyle.typeControl
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            text: (orderItem.isLive ? "LIVE · " : "") + orderItem.modelData.kind + " · "
                                  + orderItem.modelData.slides.length + (
                                      orderItem.modelData.slides.length === 1 ? " slide" :
                                                                                " slides")
                            color: orderItem.isLive ? "#ABD3BC" : LibraryStyle.tone("#888888")
                            font.pixelSize: LibraryStyle.typeMetadata
                            elide: Text.ElideRight
                        }
                    }
                }

                Accessible.onPressAction: orderPane.programView.select(index)
                onClicked: orderPane.programView.select(index)

                Text {
                    visible: orderItem.startsSection
                    x: 8
                    y: 5
                    text: orderItem.sectionName
                    color: LibraryStyle.muted
                    font.pixelSize: LibraryStyle.typeMetadata
                    font.weight: Font.Medium
                    width: parent.width - 16
                    elide: Text.ElideRight
                }
            }

            Text {
                anchors.centerIn: parent
                width: parent.width - 20
                visible: orderPane.programView.store.items.length === 0
                text: orderPane.programView.store.id
                      ? "Add songs, passages, media\nand presentations to your service." :
                        "Create your first program\nto prepare a complete service."
                color: LibraryStyle.tone("#888888")
                horizontalAlignment: Text.AlignHCenter
                font.pixelSize: LibraryStyle.typeMetadata
                wrapMode: Text.Wrap
            }
        }

        ProgramOrderDrag {
            id: orderDrag

            anchors.fill: parent
            z: 20
            view: orderList
            programView: orderPane.programView
        }
    }
}
