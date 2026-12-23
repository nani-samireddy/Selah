pragma ComponentBehavior: Bound
import QtQuick

// Editor commands only; display controls live in the output and program panels.
StudioPanel {
    id: dock

    required property var host
    property bool slidesPanelVisible: true

    signal slidesPanelToggleRequested

    width: dockRow.implicitWidth + 14
    height: 46

    anchors {
        horizontalCenter: parent.horizontalCenter
        bottom: parent.bottom
        bottomMargin: 18
    }

    Row {
        id: dockRow

        anchors.centerIn: parent
        spacing: 4

        DockButton {
            iconName: "mouse-pointer-2"
            quiet: true
            checked: !dock.host.handTool
            implicitWidth: 34
            hint: "Selection tool"

            onClicked: dock.host.handTool = false
        }

        DockButton {
            iconName: "hand"
            quiet: true
            checked: dock.host.handTool
            implicitWidth: 34
            hint: "Pan tool — drag anywhere on the canvas"

            onClicked: dock.host.handTool = true
        }

        Rectangle {
            width: 1
            height: 20
            color: LibraryStyle.tone("#383838")
            anchors.verticalCenter: parent.verticalCenter
        }

        DockButton {
            iconName: "type"
            quiet: true
            implicitWidth: 34
            hint: "Add text"

            onClicked: dock.host.doc.addText()
        }

        DockButton {
            iconName: "image"
            quiet: true
            implicitWidth: 34
            hint: "Open media library"
            enabled: !dock.host.doc.importing

            onClicked: dock.host.showLibrary()
        }

        DockButton {
            id: slidesToggle

            objectName: "toggleEditorSlidesPanel"
            visible: !dock.host.templateMode
            iconName: "layers"
            quiet: true
            checked: dock.slidesPanelVisible
            implicitWidth: 34
            hint: dock.slidesPanelVisible ? "Minimize slides and speaker notes" :
                                            "Expand slides and speaker notes"
            Accessible.name: "Toggle slides and speaker notes"

            onClicked: dock.slidesPanelToggleRequested()
        }

        DockButton {
            text: dock.host.videosPlaying ? "Pause" : "Play"
            quiet: true
            hint: "Play or pause videos in the editor (muted)"

            onClicked: dock.host.videosPlaying = !dock.host.videosPlaying
        }

        Rectangle {
            width: 1
            height: 20
            color: LibraryStyle.tone("#383838")
            anchors.verticalCenter: parent.verticalCenter
        }

        DockButton {
            objectName: "editorUndoButton"
            iconName: "undo-2"
            quiet: true
            implicitWidth: 30
            enabled: dock.host.doc.canUndo
            hint: Qt.platform.os === "osx" ? "Undo (⌘Z)" : "Undo (Ctrl+Z)"
            Accessible.name: "Undo"

            onClicked: dock.host.undoEditor()
        }

        DockButton {
            objectName: "editorRedoButton"
            iconName: "redo-2"
            quiet: true
            implicitWidth: 30
            enabled: dock.host.doc.canRedo
            hint: Qt.platform.os === "osx" ? "Redo (⇧⌘Z)" : "Redo (Ctrl+Y)"
            Accessible.name: "Redo"

            onClicked: dock.host.redoEditor()
        }

        Rectangle {
            width: 1
            height: 20
            color: LibraryStyle.divider
            anchors.verticalCenter: parent.verticalCenter
        }

        DockButton {
            iconName: "minus"
            quiet: true
            implicitWidth: 27
            hint: "Zoom out"

            onClicked: dock.host.zoom = Math.max(0.4, dock.host.zoom - 0.1)
        }

        DockButton {
            text: Math.round(dock.host.zoom * 100) + "%"
            quiet: true
            implicitWidth: 47
            hint: "Fit canvas"

            onClicked: {
                dock.host.zoom = 1;
                dock.host.panX = 0;
                dock.host.panY = 0;
            }
        }

        DockButton {
            iconName: "plus"
            quiet: true
            implicitWidth: 27
            hint: "Zoom in"

            onClicked: dock.host.zoom = Math.min(2.5, dock.host.zoom + 0.1)
        }
    }

    component DockButton: StudioButton {
        highContrast: true
    }
}
