pragma ComponentBehavior: Bound
import QtQuick
import QtCore

Item {
    id: session

    required property var host
    property bool active: false
    property bool initialized: false

    signal backRequested

    function sync() {
        if (active) {
            if (!initialized) {
                browser.restorePreferences({
                                               bible: preferences.bible,
                                               second: preferences.second,
                                               layout: preferences.layout
                                           });
                initialized = true;
            }
            browser.open();
        } else {
            browser.close();
        }
    }

    function shareBibleSettings() {
        if (!initialized)
            return;
        const selected = browser.sessionPreferences;
        preferences.bible = selected.bible;
        preferences.second = selected.second;
        preferences.layout = selected.layout;
        host.scriptureListener.configureBibles(selected.bible, selected.second);
    }

    onActiveChanged: sync()
    Component.onCompleted: {
        browser.restorePreferences({
                                       bible: preferences.bible,
                                       second: preferences.second,
                                       layout: preferences.layout
                                   });
        initialized = true;
        shareBibleSettings();
        sync();
    }

    Settings {
        id: preferences

        property string bible: ""
        property string second: ""
        property string layout: ""

        category: "ScriptureSession"
    }

    BibleLibraryPanel {
        id: browser

        objectName: "scriptureSessionBible"
        parent: session
        workspaceMode: true
        embeddedLive: true
        liveMode: true
        library: session.host.content
        templates: session.host.templates
        document: session.host.doc
        sessionController: session.host.scriptureSession
        outputs: session.host.outputs

        onSessionClosed: session.backRequested()
        onSessionPreferencesChanged: session.shareBibleSettings()
        onClosed: {
            preferences.bible = sessionPreferences.bible;
            preferences.second = sessionPreferences.second;
            preferences.layout = sessionPreferences.layout;
        }
    }
}
