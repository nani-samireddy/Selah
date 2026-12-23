pragma Singleton
import QtQuick
import QtCore

QtObject {
    property var platformHints: Qt.styleHints
    property Settings preferences: Settings {
        id: appearancePreferences

        property string theme: "dark"

        category: "Appearance"
    }
    readonly property string appearance: appearancePreferences.theme
    readonly property bool dark: appearance === "dark" || (appearance === "system"
                                                           && platformHints.colorScheme === Qt.Dark)
    readonly property int typeMetadata: 12
    readonly property int typeControl: 13
    readonly property int typeBody: 14
    readonly property int typePanel: 16
    readonly property int typeDialog: 20
    readonly property int typePage: 24
    readonly property int typeMetric: 32
    readonly property string fontFamily: "Inter"
    readonly property color background: tone("#111111")
    readonly property color panel: tone("#171717")
    readonly property color field: tone("#202020")
    readonly property color hover: tone("#282828")
    readonly property color border: tone("#343434")
    readonly property color divider: tone("#2B2B2B")
    readonly property color text: tone("#E6E6E6")
    readonly property color muted: tone("#969696")
    readonly property color focus: tone("#858585")
    readonly property int controlHeight: 32
    readonly property int controlRadius: 8
    readonly property int pagePadding: 24
    readonly property int fieldGap: 6
    readonly property int sectionGap: 16
    // Distinct neutral surfaces keep the workspace, raised panels, fields and
    // selected controls readable on lower-density displays as well as Retina.
    readonly property var darkTones: ({
                                          "#111111": "#111111",
                                          "#141414": "#151515",
                                          "#151515": "#171717",
                                          "#171717": "#1D1D1D",
                                          "#191919": "#1B1B1B",
                                          "#1F1F1F": "#262626",
                                          "#202020": "#2A2A2A",
                                          "#222222": "#2C2C2C",
                                          "#232323": "#2C2C2C",
                                          "#252525": "#2E2E2E",
                                          "#282828": "#363636",
                                          "#292929": "#363636",
                                          "#2B2B2B": "#3C3C3C",
                                          "#2C2C2C": "#3C3C3C",
                                          "#303030": "#464646",
                                          "#333333": "#515151",
                                          "#343434": "#595959",
                                          "#353535": "#4B4B4B",
                                          "#383838": "#565656",
                                          "#3A3A3A": "#4F4F4F",
                                          "#3B3B3B": "#555555",
                                          "#414141": "#5C5C5C",
                                          "#505050": "#797979",
                                          "#606060": "#898989",
                                          "#777777": "#A8A8A8",
                                          "#858585": "#C2C2C2",
                                          "#888888": "#AFAFAF",
                                          "#929292": "#B4B4B4",
                                          "#969696": "#C7C7C7",
                                          "#999999": "#BFBFBF",
                                          "#A3A3A3": "#DEDEDE",
                                          "#B8B8B8": "#D6D6D6",
                                          "#CBCBCB": "#EAEAEA",
                                          "#DDDDDD": "#F2F2F2",
                                          "#E6E6E6": "#FAFAFA",
                                          "#F1F1F1": "#FAFAFA"
                                      })

    function setAppearance(value) {
        if (!["system", "light", "dark"].includes(value))
            return;
        appearancePreferences.theme = value;
        platformHints.colorScheme = value === "system" ? Qt.Unknown : value === "dark" ? Qt.Dark :
                                                                                         Qt.Light;
    }

    // Preserve the established neutral hierarchy while adapting older controls.
    function tone(value) {
        if (dark)
            return darkTones[value.toUpperCase()] || value;
        const level = parseInt(value.slice(1, 3), 16);
        if (level <= 17)
            return "#FAFAFA";
        if (level <= 25)
            return "#FFFFFF";
        if (level <= 35)
            return "#F5F5F5";
        if (level <= 48)
            return "#EDEDED";
        if (level <= 68)
            return "#D6D6D6";
        if (level <= 90)
            return "#BDBDBD";
        if (level <= 118)
            return "#707070";
        if (level <= 160)
            return "#5E5E5E";
        if (level <= 200)
            return "#424242";
        return "#1D1D1D";
    }

    Component.onCompleted: setAppearance(appearance)
}
