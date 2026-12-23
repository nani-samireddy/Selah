pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore

SquircleSurface {
    id: control

    required property var host
    readonly property var controller: host.scriptureListener
    readonly property bool running: controller.active || controller.starting
    readonly property bool compact: host.width < 1280
    readonly property bool settingsOpen: options.opened
    readonly property var inputs: [
        {
            id: "",
            name: "System default input"
        }
    ].concat(controller.devices)
    readonly property bool inputAvailable: inputs.some(row => row.id === preferences.deviceId)
    readonly property bool ready: controller.model.ready && controller.translation.length > 0
                                  && inputAvailable
    property bool startPending: false

    function toggle() {
        if (running) {
            startPending = false;
            controller.stop();
        } else if (ready) {
            startPending = true;
            controller.start(preferences.deviceId, preferences.language);
        } else {
            options.open();
        }
    }

    implicitWidth: buttons.implicitWidth + 8
    implicitHeight: 36
    radius: 8
    color: LibraryStyle.field
    border.color: running ? LibraryStyle.focus : LibraryStyle.divider
    Accessible.role: Accessible.Grouping
    Accessible.name: "Scripture listening"

    Settings {
        id: preferences

        property string deviceId: ""
        property string language: "auto"

        category: "ScriptureListeningInput"
    }

    Connections {
        function onChanged() {
            if (!control.startPending)
                return;
            if (control.controller.active) {
                control.startPending = false;
                options.close();
            } else if (!control.controller.starting) {
                control.startPending = false;
                options.open();
            }
        }

        target: control.controller
    }

    RowLayout {
        id: buttons

        anchors.centerIn: parent
        spacing: 2

        LibraryButton {
            objectName: "scriptureListenButton"
            text: control.compact ? "" : control.running ? "Stop listening" : "Listen"
            iconName: control.running ? "square" : "mic"
            implicitHeight: 28
            selected: control.running
            quiet: !selected
            hint: control.running ? "Stop listening for Scripture" :
                                    "Listen for spoken Scripture references"

            onClicked: control.toggle()
        }

        Rectangle {
            Layout.preferredWidth: 1
            Layout.preferredHeight: 18
            color: LibraryStyle.divider
        }

        LibraryButton {
            objectName: "scriptureListeningSettingsButton"
            iconName: "settings-2"
            implicitWidth: 28
            implicitHeight: 28
            quiet: true
            selected: options.visible
            hint: "Listening settings · Microphone and language"

            onClicked: options.visible ? options.close() : options.open()
        }
    }

    Popup {
        id: options

        objectName: "scriptureListeningSettings"
        x: control.width - width
        y: control.height + 6
        width: 340
        implicitHeight: settingsContent.implicitHeight + topPadding + bottomPadding
        padding: 14
        margins: 8
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: SquircleSurface {
            color: LibraryStyle.panel
            border.color: LibraryStyle.border
            radius: 10
        }
        contentItem: ColumnLayout {
            id: settingsContent

            spacing: 10

            Text {
                text: "Listening settings"
                color: LibraryStyle.text
                font.pixelSize: LibraryStyle.typePanel
                Layout.fillWidth: true
            }

            LibraryCombo {
                objectName: "scriptureListeningInput"
                model: control.inputs
                textRole: "name"
                currentIndex: control.inputs.findIndex(row => row.id === preferences.deviceId)
                placeholderText: "Choose microphone or mixer input…"
                Accessible.name: "Scripture listening audio input"
                Layout.fillWidth: true
                enabled: !control.running

                onActivated: index => preferences.deviceId = control.inputs[index].id
            }

            LibraryCombo {
                readonly property var languages: ["auto", "te", "en"]

                objectName: "scriptureListeningLanguage"
                model: ["Automatic · Telugu + English", "Telugu", "English"]
                currentIndex: languages.indexOf(preferences.language)
                Accessible.name: "Optional spoken language"
                Layout.fillWidth: true
                enabled: !control.running

                onActivated: index => preferences.language = languages[index]
            }

            LibraryCaption {
                visible: control.running || !control.inputAvailable
                text: control.running ? "Stop listening to change microphone or language." :
                                        "The selected microphone is disconnected. Choose another input."
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            LibraryCaption {
                visible: !control.controller.model.ready
                text: control.controller.model.status
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            ProgressBar {
                visible: control.controller.model.busy
                value: control.controller.model.progress
                Layout.fillWidth: true
            }

            LibraryButton {
                visible: !control.controller.model.ready
                text: control.controller.model.busy ? "Cancel download" :
                                                      "Download speech model · 575 MB"
                iconName: "download"
                Layout.fillWidth: true

                onClicked: control.controller.model.busy ? control.controller.model.cancel() :
                                                           control.controller.model.install()
            }

            LibraryCaption {
                text: control.controller.status
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }

            LibraryCaption {
                visible: control.controller.lastHeard.length > 0
                text: "Last heard: “" + control.controller.lastHeard + "”"
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            LibraryCaption {
                text: "Uses Scripture mode’s Bibles. Audio stays local and is not saved."
                wrapMode: Text.Wrap
                Layout.fillWidth: true
            }
        }
    }
}
