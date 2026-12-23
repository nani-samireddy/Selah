pragma ComponentBehavior: Bound
import QtQuick
import QtCore

Row {
    id: toggle

    required property string category
    property string defaultMode: "grid"
    property string namePrefix: "cue"
    readonly property string viewMode: stored.viewMode === "list" ? "list" : "grid"

    spacing: 2

    Settings {
        id: stored

        property string viewMode: toggle.defaultMode

        category: toggle.category
    }

    StudioButton {
        objectName: toggle.namePrefix + "GridViewButton"
        iconName: "layout-grid"
        hint: "Grid view"
        selected: toggle.viewMode === "grid"
        highContrast: true
        quiet: !selected
        implicitWidth: 28

        onClicked: stored.viewMode = "grid"
    }

    StudioButton {
        objectName: toggle.namePrefix + "ListViewButton"
        iconName: "list-ordered"
        hint: "List view"
        selected: toggle.viewMode === "list"
        highContrast: true
        quiet: !selected
        implicitWidth: 28

        onClicked: stored.viewMode = "list"
    }
}
