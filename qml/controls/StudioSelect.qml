pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls

ComboBox {
    id: box

    implicitHeight: LibraryStyle.controlHeight
    font.weight: Font.Normal
    font.pixelSize: LibraryStyle.typeControl

    background: Rectangle {
        radius: 5
        color: box.hovered ? LibraryStyle.tone("#2D2D2D") : LibraryStyle.tone("#252525")
        border.color: box.activeFocus ? LibraryStyle.tone("#888888") : LibraryStyle.tone("#383838")
    }
    contentItem: Text {
        renderType: Text.QtRendering
        leftPadding: 10
        rightPadding: 26
        text: box.displayText
        color: LibraryStyle.text
        font: box.font
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
    indicator: StudioIcon {
        name: "chevron-down"
        x: box.width - 24
        y: (box.height - height) / 2
        tone: LibraryStyle.muted
    }
    delegate: ItemDelegate {
        id: optionDelegate

        required property var modelData

        width: box.width
        height: 32

        contentItem: Text {
            renderType: Text.QtRendering
            text: optionDelegate.modelData
            color: LibraryStyle.tone("#DEDEDE")
            font.pixelSize: LibraryStyle.typeControl
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            color: optionDelegate.hovered ? LibraryStyle.tone("#383838") : LibraryStyle.tone(
                                                "#242424")
        }
    }
    popup: Popup {
        y: box.height + 5
        width: box.width
        padding: 4
        implicitHeight: Math.min(240, contentItem.implicitHeight + 8)

        background: Rectangle {
            color: LibraryStyle.tone("#242424")
            radius: 7
            border.color: LibraryStyle.tone("#444444")
        }
        contentItem: ListView {
            clip: true
            implicitHeight: contentHeight
            model: box.popup.visible ? box.delegateModel : null
            currentIndex: box.highlightedIndex

            ScrollIndicator.vertical: ScrollIndicator {
            }
        }
    }
}
