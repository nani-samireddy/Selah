pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

Popup {
    id: panel

    property bool workspaceMode: false
    property bool embeddedLive: false
    required property var library
    required property var templates
    required property var document
    property var programTarget: null
    property var versions: library.translations
    property var version: versions[versionPicker.currentIndex] || ({})
    property var bookList: library.books(version.id || "")
    property var book: bookList[bookPicker.currentIndex] || ({})
    property var chapterList: library.chapters(version.id || "", book.code || "")
    property int chapterIndex: 0
    property var chapter: chapterList[chapterIndex] || ({})
    property int highlightedVerse: -1
    property var chapterVerses: library.passage(version.id || "", book.code || "", chapter.chapter
                                                || 1, chapter.first ?? 1, chapter.last ?? 1)
    property var verses: []
    property var selected: []
    property int selectionAnchor: -1
    property string message: ""
    property var referenceChoices: []
    property var referenceResolution: ({})
    readonly property var secondaryVersions: [
        {
            id: "",
            title: "None · single Bible"
        }
    ].concat(versions.filter(record => record.id !== version.id))
    readonly property string secondaryId: (secondaryVersions[secondaryPicker.currentIndex]
                                           || {}).id || ""
    readonly property var pairedSelection: library.pairScripture(selected.length ? selected.map(i
                                                                                                => verses[i]) :
                                                                                   verses, secondaryId)
    readonly property string pairingError: pairedSelection.error || ""
    property bool searchMode: search.text.trim().length > 0
    property bool liveMode: false
    readonly property bool keyboardNavigationAllowed: {
        if (!opened)
            return false;
        const window = scriptureContent.Window.window;
        let item = window ? window.activeFocusItem : null;
        while (item) {
            if (item.cursorPosition !== undefined || item instanceof ComboBox
                    || item instanceof SpinBox)
                return false;
            item = item.parent;
        }
        return true;
    }
    property var sessionController: null
    property var outputs: null
    readonly property var liveAnchor: sessionController ? sessionController.readingLocation : ({})
    property string browseBook: ""
    property int browseChapter: 1
    property int browseVerse: 1
    property bool takePending: false
    readonly property var sessionPreferences: ({
                                                   bible: version.id || "",
                                                   second: secondaryId,
                                                   layout: templateChoice.selectedId
                                               })

    signal sessionClosed
    signal contentAdded(bool toProgram)

    function restorePreferences(preferences) {
        const primaryIndex = versions.findIndex(row => row.id === preferences.bible);
        if (primaryIndex >= 0)
            versionPicker.currentIndex = primaryIndex;
        secondaryPicker.currentIndex = Math.max(0, secondaryVersions.findIndex(row => row.id
                                                                                      === preferences.second));
        templateChoice.selectedId = preferences.layout || "";
    }

    function stageSelection() {
        if (!liveMode || !opened || !sessionController)
            return;
        if (!selected.length || pairingError) {
            sessionController.clearPreview();
            return;
        }
        sessionController.previewScripture(pairedSelection.verses || [], templateChoice.definition,
                                           lines.value);
    }

    function presentSelection() {
        const page = stagedPreview.page;
        stageSelection();
        if (sessionController.presentScripture(page, embeddedLive))
            stagedPreview.page = page;
    }

    // Reading controls follow the live passage, including recovered sessions.
    function continueReading(delta) {
        if (sessionController.advanceScripture(delta))
            return;
        if (liveAnchor.book)
            navigatePassage(liveAnchor, delta, true);
    }

    function handleNavigationKey(event) {
        if (!keyboardNavigationAllowed || event.modifiers !== Qt.NoModifier)
            return;
        if (event.key === Qt.Key_Up || event.key === Qt.Key_Left) {
            navigateSelection(-1);
            event.accepted = true;
        } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Right) {
            navigateSelection(1);
            event.accepted = true;
        }
    }

    function navigateSelection(delta) {
        if (!verses.length)
            return;
        const index = selected.length ? selected[delta < 0 ? 0 : selected.length - 1] + delta : (
                                            delta > 0 ? 0 : verses.length - 1);
        if (index >= 0 && index < verses.length) {
            selected = [index];
            syncSidebar(verses[index]);
            verseView.currentIndex = index;
            verseView.positionViewAtIndex(index, ListView.Contain);
            return;
        }
        if (!searchMode || referenceResolution.code)
            navigatePassage(verses[delta > 0 ? verses.length - 1 : 0], delta, false);
    }

    // Arrow keys browse; only explicit presentation controls set takeLive.
    function navigatePassage(anchor, delta, takeLive) {
        const translation = takeLive ? (anchor.translation || version.id) : version.id;
        const books = library.books(translation);
        let b = books.findIndex(row => row.code === anchor.book);
        while (b >= 0 && b < books.length) {
            const chapters = library.chapters(translation, books[b].code);
            let c = books[b].code === anchor.book ? chapters.findIndex(row => row.chapter
                                                                              === anchor.chapter) : (
                                                        delta > 0 ? 0 : chapters.length - 1);
            while (c >= 0 && c < chapters.length) {
                const ch = chapters[c];
                const rows = library.passage(translation, books[b].code, ch.chapter, ch.first,
                                             ch.last);

                const candidates = rows.filter(row => row.book !== anchor.book || row.chapter
                                                      !== anchor.chapter || (delta > 0 ? row.verse
                                                                                         > anchor.verse :
                                                                                         row.verse
                                                                                         < anchor.verse));
                if (candidates.length) {
                    const row = candidates[delta > 0 ? 0 : candidates.length - 1];
                    takePending = takeLive;
                    openPassage(translation, row.book, row.chapter, row.verse, row.verse);
                    return;
                }
                c += delta;
            }
            b += delta;
        }
        message = "No further verses in this Bible.";
    }

    function addToTarget(programId = "") {
        if (pairingError) {
            message = pairingError;
            return;
        }
        const rows = pairedSelection.verses || [];
        const target = programTarget || document;
        const ok = programTarget ? target.addScripture(rows, lines.value, templateChoice.definition,
                                                       programId) : target.addScriptureSlides(rows,
                                                                                              lines.value,
                                                                                              templateChoice.definition);
        if (ok && (!programTarget || !programId || programId === programTarget.id))
            finishAddition();
        else
            message = target.status;
    }

    function finishAddition() {
        let toProgram = !!programTarget;
        close();
        contentAdded(toProgram);
    }

    function chooseChapter(number) {
        chapterIndex = chapterList.findIndex(chapter => chapter.chapter === number);
        browseBook = book.code || "";
        browseChapter = number;
        browseVerse = 1;
        search.clear();
        refresh();
    }

    function refresh() {
        debounce.stop();
        selected = [];
        selectionAnchor = -1;
        message = "";
        const resolution = searchMode ? library.resolveReference(version.id || "", search.text) : (
                                            {});
        referenceResolution = resolution;
        referenceChoices = resolution.choices || [];
        message = resolution.error || "";
        verses = message ? [] : searchMode ? library.searchVerses(version.id || "", search.text) :
                                             chapterVerses;
        highlightedVerse = -1;
        verseView.positionViewAtBeginning();
    }

    function schedule() {
        debounce.restart();
    }

    function syncSidebar(verse) {
        if (!verse) {
            highlightedVerse = -1;
            return;
        }
        const bookIndex = bookList.findIndex(row => row.code === verse.book);
        if (bookIndex < 0)
            return;
        browseBook = verse.book;
        browseChapter = verse.chapter;
        browseVerse = verse.verse;
        // Programmatic selection preserves the active search and its result indices.
        bookPicker.currentIndex = bookIndex;
        const nextChapter = chapterList.findIndex(row => row.chapter === verse.chapter);
        if (nextChapter < 0)
            return;
        chapterIndex = nextChapter;
        highlightedVerse = verse.verse;
    }

    function choose(index) {
        chooseWithModifiers(index, Qt.NoModifier);
    }

    function chooseWithModifiers(index, modifiers) {
        if (index < 0 || index >= verses.length)
            return;
        let rows = selected.slice();
        const range = liveMode && (modifiers & Qt.ShiftModifier);
        const extend = modifiers & (Qt.ControlModifier | Qt.MetaModifier);
        if (range) {
            const anchor = selectionAnchor >= 0 ? selectionAnchor : index;
            rows = [];
            for (let i = Math.min(anchor, index); i <= Math.max(anchor, index); ++i)
                rows.push(i);
        } else if (liveMode && !extend) {
            rows = [index];
            selectionAnchor = index;
        } else {
            const at = rows.indexOf(index);
            if (at >= 0)
                rows.splice(at, 1);
            else
                rows.push(index);
            selectionAnchor = index;
        }
        rows.sort((a, b) => a - b);
        selected = rows;
        syncSidebar(rows.includes(index) ? verses[index] : rows.length ? verses[rows[rows.length
                                                                                     - 1]] : null);
        verseView.currentIndex = index;
        scriptureContent.forceActiveFocus();
    }

    function jumpToVerse(number) {
        if (searchMode) {
            search.text = "";
            debounce.stop();
            refresh();
        }
        debounce.stop();
        const index = verses.findIndex(verse => verse.verse === number);
        if (index < 0)
            return;
        scriptureContent.forceActiveFocus();
        syncSidebar(verses[index]);
        selected = [index];
        selectionAnchor = index;
        verseView.forceLayout();
        verseView.currentIndex = index;
        verseView.positionViewAtIndex(index, ListView.Center);
        Qt.callLater(() => {
            if (panel.highlightedVerse !== number)
                return;
            debounce.stop();
            verseView.forceLayout();
            verseView.currentIndex = index;
            verseView.positionViewAtIndex(index, ListView.Center);
        });
    }

    function openPassage(translation, code, chapterNumber, first, last) {
        search.text = "";
        for (let i = 0; i < versions.length; i++)
            if (versions[i].id === translation)
                versionPicker.currentIndex = i;
        for (let i = 0; i < bookList.length; i++)
            if (bookList[i].code === code)
                bookPicker.currentIndex = i;
        for (let i = 0; i < chapterList.length; i++)
            if (chapterList[i].chapter === chapterNumber)
                chapterIndex = i;
        Qt.callLater(function () {
            debounce.stop();
            panel.refresh();
            panel.jumpToVerse(first);
            panel.selected = panel.verses.map((verse, index) => verse.verse >= first && verse.verse
                                                                <= last ? index : -1).filter(index
                                                                                             => index
                                                                                                >= 0);
            if (panel.takePending) {
                panel.takePending = false;
                panel.presentSelection();
            }
        });
    }

    closePolicy: workspaceMode ? Popup.NoAutoClose : Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: workspaceMode ? parent.width : Math.min(1000, parent.width - 40)
    height: workspaceMode ? parent.height : Math.min(740, parent.height - 40)
    x: workspaceMode ? 0 : (parent.width - width) / 2
    y: workspaceMode ? 0 : (parent.height - height) / 2
    modal: !workspaceMode
    focus: true
    padding: embeddedLive ? 12 : LibraryStyle.pagePadding

    background: SquircleSurface {
        color: LibraryStyle.panel
        border.width: panel.workspaceMode ? 0 : 1
        border.color: LibraryStyle.tone("#3B3B3B")
        radius: panel.workspaceMode ? 0 : 12
    }

    onPairedSelectionChanged: if (liveMode)
                                  Qt.callLater(stageSelection)
    onSelectedChanged: {
        stagedPreview.page = 0;
        stageSelection();
    }
    onOpened: {
        if (!embeddedLive || !verses.length)
            refresh();
        else
            stageSelection();
    }

    Connections {
        function onBibleImported(translationId) {
            for (let i = 0; i < panel.versions.length; ++i)
                if (panel.versions[i].id === translationId)
                    versionPicker.currentIndex = i;
            bookPicker.currentIndex = 0;
            panel.chapterIndex = 0;
            search.text = "";
            Qt.callLater(panel.refresh);
        }

        function onChanged() {
            if (panel.opened)
                panel.schedule();
        }

        target: panel.library
    }

    Timer {
        id: debounce

        interval: 230

        onTriggered: panel.refresh()
    }

    BibleImportDialog {
        id: importDialog

        parent: Overlay.overlay
        library: panel.library
    }

    ColumnLayout {
        id: scriptureContent

        clip: panel.embeddedLive
        focus: true
        anchors.fill: parent
        spacing: panel.embeddedLive ? (panel.availableHeight < 400 ? 6 : 8) : 16

        Keys.onPressed: event => panel.handleNavigationKey(event)

        RowLayout {
            visible: !panel.embeddedLive

            Column {
                spacing: 5

                Text {
                    font.family: LibraryStyle.fontFamily
                    text: panel.liveMode ? "Scripture" : "Bible"
                    color: LibraryStyle.tone("#EEEEEE")
                    font.pixelSize: LibraryStyle.typeDialog
                    font.weight: Font.Medium
                }

                Text {
                    font.family: LibraryStyle.fontFamily
                    text: panel.liveMode
                          ? "Arrow keys browse verses. Only Present changes the live slide." :
                            "Find a passage. Bring the Word to the screen."
                    color: LibraryStyle.tone("#929292")
                    font.pixelSize: LibraryStyle.typeMetadata
                }
            }

            Item {
                Layout.fillWidth: true
            }

            LibraryButton {
                text: panel.library.busy ? (panel.library.bibleImportPhase === "downloading"
                                            ? "Downloading…" : "Importing…") : "Import translation"
                visible: !panel.liveMode
                enabled: !panel.library.busy

                onClicked: importDialog.open()
            }

            LibraryButton {
                text: "Close"
                visible: !panel.workspaceMode || panel.liveMode
                quiet: true

                onClicked: panel.liveMode ? panel.sessionClosed() : panel.close()
            }
        }

        BibleImportProgress {
            library: panel.library
            Layout.fillWidth: true
        }

        RowLayout {
            objectName: "bibleTranslationRow"
            Layout.fillWidth: true
            spacing: 12

            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                spacing: 6

                LibraryCaption {
                    visible: !panel.embeddedLive || panel.availableHeight >= 400
                    text: "Bible"
                }

                LibraryCombo {
                    id: versionPicker

                    objectName: "bibleVersionPicker"
                    Layout.fillWidth: true
                    model: panel.versions
                    textRole: "abbreviation"
                    Accessible.name: "Bible translation"
                    placeholderText: "Select primary Bible…"

                    onActivated: {
                        const code = panel.bookList.some(row => row.code === panel.browseBook)
                              ? panel.browseBook : (panel.bookList[0] || {}).code;
                        const chapters = panel.library.chapters(panel.version.id, code || "");
                        const ch = chapters.find(row => row.chapter === panel.browseChapter)
                              || chapters[0];
                        secondaryPicker.currentIndex = 0;
                        if (ch) {
                            const verses = panel.library.passage(panel.version.id, code, ch.chapter, ch.first,
                                                                 ch.last);
                            const verse = verses.find(row => row.verse === panel.browseVerse)
                                  || verses[0];


                            if (verse)
                                panel.openPassage(panel.version.id, code, ch.chapter, verse.verse,
                                                  verse.verse);
                        } else {
                            panel.refresh();
                        }
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                Layout.minimumWidth: 0
                spacing: 6

                LibraryCaption {
                    visible: !panel.embeddedLive || panel.availableHeight >= 400
                    text: "Second Bible (optional)"
                }

                LibraryCombo {
                    id: secondaryPicker

                    objectName: "bibleSecondaryPicker"
                    Layout.fillWidth: true
                    model: panel.secondaryVersions
                    textRole: "title"
                    displayText: panel.embeddedLive ? (currentIndex > 0 ? "Second: " + currentText :
                                                                          "Add a second Bible…") :
                                                      currentText
                    Accessible.name: "Second Bible translation"
                    placeholderText: "Select second Bible (optional)…"

                    onActivated: {
                        panel.message = "";
                        templateChoice.selectedId = "";
                    }
                }
            }
        }

        RowLayout {
            id: passageBody

            objectName: "scripturePassageBody"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            Layout.preferredHeight: 1
            clip: panel.embeddedLive
            spacing: panel.embeddedLive ? 16 : 24

            ColumnLayout {
                id: scriptureSidebar

                Layout.minimumHeight: 0
                clip: panel.embeddedLive
                Layout.preferredWidth: panel.embeddedLive ? 190 : 250
                Layout.minimumWidth: panel.embeddedLive ? 170 : 220
                Layout.maximumWidth: panel.embeddedLive ? 210 : 260
                Layout.fillHeight: true
                spacing: panel.embeddedLive ? 6 : 12

                LibraryCombo {
                    id: bookPicker

                    objectName: "bibleBookPicker"
                    Layout.fillWidth: true
                    model: panel.bookList
                    textRole: "name"
                    Accessible.name: "Bible book"
                    placeholderText: "Select a book…"

                    onActivated: {
                        panel.chapterIndex = 0;
                        panel.browseBook = panel.book.code || "";
                        panel.browseChapter = 1;
                        panel.browseVerse = 1;
                        search.clear();
                        panel.refresh();
                    }
                }

                LibraryCombo {
                    objectName: "liveScriptureChapterPicker"
                    visible: panel.embeddedLive
                    Layout.fillWidth: true
                    model: panel.chapterList.map(chapter => "Chapter " + chapter.chapter)
                    currentIndex: panel.chapterIndex
                    placeholderText: "Select a chapter…"
                    Accessible.name: "Scripture chapter"

                    onActivated: index => panel.chooseChapter(panel.chapterList[index].chapter)
                }

                LibraryCaption {
                    visible: !panel.embeddedLive
                    text: "Chapters · " + panel.chapterList.length
                }

                ScriptureNumberGrid {
                    objectName: "bibleChapterGrid"
                    visible: !panel.embeddedLive
                    Layout.fillWidth: true
                    Layout.minimumHeight: 32
                    Layout.maximumHeight: Math.max(32, (panel.availableHeight - 250) * 0.4)
                    Layout.preferredHeight: Math.min(217, Math.ceil(panel.chapterList.length / 6) * 37,
                                                     Math.max(32, (panel.availableHeight - 250)
                                                              * 0.4))
                    numbers: panel.chapterList.map(chapter => chapter.chapter)
                    selectedNumber: panel.chapter.chapter || 1
                    accessiblePrefix: "Chapter"

                    onChosen: number => panel.chooseChapter(number)
                }

                LibraryCaption {
                    text: "Verses · " + panel.chapterVerses.length
                }

                ScriptureNumberGrid {
                    objectName: "bibleVerseGrid"
                    Layout.minimumHeight: panel.embeddedLive ? 32 : 69
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    numbers: panel.chapterVerses.map(verse => verse.verse)
                    selectedNumber: panel.highlightedVerse
                    accessiblePrefix: "Go to verse"

                    onChosen: number => panel.jumpToVerse(number)
                    onDoubleChosen: number => {
                        if (panel.liveMode) {
                            panel.jumpToVerse(number);
                            panel.presentSelection();
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillHeight: true
                implicitWidth: 1
                color: LibraryStyle.divider
            }

            ColumnLayout {
                id: passageResults

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                clip: panel.embeddedLive
                spacing: panel.embeddedLive ? 6 : 12

                LibraryField {
                    id: search

                    leadingIcon: "search"
                    objectName: "scriptureSearch"
                    Layout.fillWidth: true
                    placeholderText: "Search reference or verse text…"

                    onTextChanged: panel.schedule()
                }

                Flow {
                    Layout.fillWidth: true
                    spacing: 6
                    visible: panel.referenceChoices.length > 0

                    Repeater {
                        model: panel.referenceChoices

                        LibraryButton {
                            required property var modelData

                            text: modelData.name + " · " + modelData.query

                            onClicked: search.text = modelData.query
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true

                    Text {
                        text: panel.searchMode ? panel.verses.length + " search results" : (
                                                     panel.book.name || "") + " " + (
                                                     panel.chapter.chapter || 1) + " · "
                                                 + panel.verses.length + " verses"
                        font.family: LibraryStyle.fontFamily
                        font.pixelSize: LibraryStyle.typeControl
                        color: LibraryStyle.text
                        Layout.fillWidth: true
                    }

                    LibraryButton {
                        text: "Clear search"
                        visible: panel.searchMode
                        quiet: true

                        onClicked: search.clear()
                    }

                    LibraryButton {
                        objectName: "scriptureSelectResults"
                        text: panel.selected.length ? "Clear selection (" + panel.selected.length
                                                      + ")" : panel.searchMode ? "Select results" :
                                                                                 "Select chapter"
                        quiet: true
                        enabled: panel.verses.length > 0

                        onClicked: panel.selected = panel.selected.length ? [] : panel.verses.map((
                                                                                                      verse, index)
                                                                                                  => index)
                    }
                }

                LibraryCaption {
                    visible: panel.liveMode && !panel.embeddedLive
                    text: "PREVIEW · Double-click a verse to present"
                    color: LibraryStyle.text
                    Layout.fillWidth: true
                }

                ScriptureSessionPreview {
                    id: stagedPreview

                    visible: panel.liveMode && (!panel.embeddedLive || passageResults.height >= 300)
                    Layout.maximumHeight: visible ? Layout.preferredHeight : 0
                    Layout.minimumHeight: 0
                    controller: panel.sessionController
                    textAppearance: panel.embeddedLive && panel.outputs
                                    ? panel.outputs.compositionTextStyle : ({})
                    backgroundOverride: panel.embeddedLive && panel.outputs && Object.keys(
                                            panel.outputs.compositionBackground).length > 0
                                        ? panel.outputs.compositionBackground : null
                    Layout.fillWidth: true
                    Layout.preferredHeight: panel.liveMode ? Math.min(width * 9 / 16, panel.embeddedLive ? Math.max(
                                                                                                               0, Math.min(
                                                                                                                   180, passageResults.height
                                                                                                                   - 200)) : 260) :
                                                             0
                }

                ListView {
                    id: verseView

                    objectName: "scriptureVerseList"
                    Layout.minimumHeight: panel.embeddedLive ? 64 : 0
                    keyNavigationEnabled: false
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 7
                    model: panel.verses

                    ScrollBar.vertical: ScrollBar {
                    }
                    delegate: ItemDelegate {
                        id: verseItem

                        required property var modelData
                        required property int index
                        readonly property var secondaryMatches: panel.secondaryId
                                                                ? panel.library.passage(
                                                                      panel.secondaryId,
                                                                      modelData.book,
                                                                      modelData.chapter,
                                                                      modelData.verse,
                                                                      modelData.verse) : []
                        readonly property var secondaryVerse: secondaryMatches[0] || ({})
                        property bool chosen: panel.selected.indexOf(index) >= 0
                        property bool located: !panel.searchMode && panel.highlightedVerse
                                               === modelData.verse

                        width: ListView.view.width - 12
                        height: verseColumn.implicitHeight + 32
                        padding: 16
                        objectName: "bibleVerseCard_" + index

                        background: SquircleSurface {
                            color: verseItem.located ? (LibraryStyle.dark ? "#36303E" : "#EEE7F6") :
                                                       verseItem.chosen ? LibraryStyle.tone(
                                                                              "#2D2D2D") :
                                                                          verseItem.hovered
                                                                          ? LibraryStyle.tone(
                                                                                "#262626") :
                                                                            LibraryStyle.tone(
                                                                                "#222222")
                            border.color: verseItem.located ? (LibraryStyle.dark ? "#B99BCD" :
                                                                                   "#79528F") :
                                                              verseItem.chosen ? LibraryStyle.tone(
                                                                                     "#686868") :
                                                                                 LibraryStyle.tone(
                                                                                     "#303030")
                            radius: 7
                        }
                        contentItem: Column {
                            id: verseColumn

                            spacing: 8

                            Text {
                                font.family: LibraryStyle.fontFamily
                                text: (verseItem.chosen ? "Selected · " : "")
                                      + verseItem.modelData.reference
                                font.pixelSize: LibraryStyle.typeMetadata
                                color: verseItem.chosen ? LibraryStyle.tone("#E2E2E2") :
                                                          LibraryStyle.tone("#999999")
                            }

                            Text {
                                font.family: /[\u0C00-\u0C7F]/.test(text) ? "Noto Sans Telugu" :
                                                                            /[\u0900-\u097F]/.test(
                                                                                text) ? "Noto Sans Devanagari" :
                                                                                        LibraryStyle.fontFamily
                                width: parent.width
                                text: verseItem.modelData.text
                                color: LibraryStyle.tone("#E0E0E0")
                                font.pixelSize: LibraryStyle.typeBody
                                wrapMode: Text.Wrap
                            }

                            Text {
                                visible: !!panel.secondaryId
                                width: parent.width
                                text: verseItem.secondaryVerse.abbreviation || (
                                          panel.secondaryVersions[secondaryPicker.currentIndex]
                                          || {}).title || "Second Bible"
                                color: LibraryStyle.muted
                                font.family: LibraryStyle.fontFamily
                                font.pixelSize: LibraryStyle.typeMetadata
                            }

                            Text {
                                visible: !!panel.secondaryId
                                width: parent.width
                                text: verseItem.secondaryVerse.text
                                      || "This reference is missing in the second Bible."
                                color: LibraryStyle.text
                                font.family: /[\u0C00-\u0C7F]/.test(text) ? "Noto Sans Telugu" :
                                                                            /[\u0900-\u097F]/.test(
                                                                                text) ? "Noto Sans Devanagari" :
                                                                                        LibraryStyle.fontFamily
                                font.pixelSize: LibraryStyle.typeBody
                                wrapMode: Text.Wrap
                            }
                        }

                        Keys.onPressed: event => panel.handleNavigationKey(event)
                        onClicked: panel.choose(index)

                        MouseArea {
                            objectName: "scriptureVersePointer_" + verseItem.index
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton
                            cursorShape: Qt.PointingHandCursor

                            onClicked: mouse => panel.chooseWithModifiers(verseItem.index,
                                                                          mouse.modifiers)
                            onDoubleClicked: {
                                if (panel.liveMode) {
                                    panel.choose(verseItem.index);
                                    panel.presentSelection();
                                }
                            }
                        }
                    }

                    onHeightChanged: {
                        if (panel.embeddedLive && panel.selected.length)
                            Qt.callLater(() => verseView.positionViewAtIndex(
                                                   panel.selected[panel.selected.length - 1],
                                                   ListView.Contain));
                    }
                    Keys.onPressed: event => panel.handleNavigationKey(event)

                    Text {
                        font.family: LibraryStyle.fontFamily
                        anchors.centerIn: parent
                        text: "No matching verses. Try another passage or phrase."
                        visible: panel.verses.length === 0
                        font.pixelSize: LibraryStyle.typeControl
                        color: LibraryStyle.tone("#888888")
                    }
                }
            }
        }

        RowLayout {
            visible: !panel.liveMode

            TemplateSelector {
                id: templateChoice

                library: panel.templates
                kind: "scripture"
                dualScripture: !!panel.secondaryId
                Layout.fillWidth: true

                onSelectedIdChanged: Qt.callLater(panel.stageSelection)
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 1
            color: LibraryStyle.tone("#333333")
        }

        RowLayout {
            visible: !panel.liveMode

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    font.family: LibraryStyle.fontFamily
                    Layout.fillWidth: true
                    text: panel.version.title || ""
                    font.pixelSize: LibraryStyle.typeMetadata
                    color: LibraryStyle.tone("#BBBBBB")
                    elide: Text.ElideRight
                }

                Text {
                    font.family: LibraryStyle.fontFamily
                    Layout.fillWidth: true
                    text: (panel.version.copyright || "") + " · " + (panel.version.license || "")
                    font.pixelSize: LibraryStyle.typeMetadata
                    color: LibraryStyle.tone("#888888")
                    wrapMode: Text.Wrap
                }

                Text {
                    font.family: LibraryStyle.fontFamily
                    text: panel.message || panel.pairingError || panel.library.status
                    Layout.maximumWidth: 620
                    wrapMode: Text.Wrap
                    font.pixelSize: LibraryStyle.typeMetadata
                    color: LibraryStyle.tone("#AAAAAA")
                }
            }

            LibraryButton {
                text: "Source"
                quiet: true

                onClicked: Qt.openUrlExternally(panel.version.source)
            }

            Text {
                font.family: LibraryStyle.fontFamily
                text: "Lines / slide"
                color: LibraryStyle.tone("#999999")
                font.pixelSize: LibraryStyle.typeMetadata
            }

            LibrarySpinBox {
                id: lines

                from: 1
                to: 6
                value: 4
                implicitWidth: 100
            }

            ProgramAddButton {
                objectName: "bibleProgramDestination"
                visible: !!panel.programTarget
                store: panel.programTarget
                ready: panel.verses.length > 0 && !panel.pairingError

                onAddRequested: programId => panel.addToTarget(programId)
            }

            LibraryButton {
                visible: !panel.programTarget
                text: panel.selected.length ? "Add " + panel.selected.length + " verses" :
                                              "Add passage"
                iconName: "plus"
                accented: true
                enabled: panel.verses.length > 0 && !panel.pairingError

                onClicked: panel.addToTarget()
            }
        }

        RowLayout {
            objectName: "scripturePresentationActions"
            visible: panel.liveMode
            Layout.fillWidth: true
            Layout.fillHeight: false
            Layout.minimumHeight: LibraryStyle.controlHeight
            Layout.preferredHeight: LibraryStyle.controlHeight
            Layout.maximumHeight: LibraryStyle.controlHeight

            LibraryButton {
                text: panel.embeddedLive ? "" : "Present previous"
                implicitWidth: panel.embeddedLive ? LibraryStyle.controlHeight :
                                                    implicitContentWidth + leftPadding
                                                    + rightPadding
                iconName: "chevron-left"
                hint: "Present previous verse or slide"
                enabled: !!panel.liveAnchor.book

                onClicked: panel.continueReading(-1)
            }

            LibraryButton {
                text: panel.embeddedLive ? "" : "Present next"
                implicitWidth: panel.embeddedLive ? LibraryStyle.controlHeight :
                                                    implicitContentWidth + leftPadding
                                                    + rightPadding
                iconName: "chevron-right"
                hint: "Present next verse or the next slide of a split passage"
                enabled: !!panel.liveAnchor.book

                onClicked: panel.continueReading(1)
            }

            LibraryCaption {
                Layout.fillWidth: true
                maximumLineCount: 1
                elide: Text.ElideRight
                ToolTip.text: text
                ToolTip.visible: actionMessageHover.hovered && truncated
                text: panel.message || panel.pairingError || (panel.sessionController
                                                              ? panel.sessionController.status : "")

                HoverHandler {
                    id: actionMessageHover
                }
            }

            LibraryButton {
                objectName: "scripturePresentSelection"
                text: panel.selected.length > 1 ? "Present passage" : "Present verse"
                iconName: "play"
                accented: true
                enabled: panel.selected.length > 0 && !panel.pairingError && !
                         !panel.sessionController && panel.sessionController.slides.length > 0

                onClicked: panel.presentSelection()
            }
        }
    }
}
