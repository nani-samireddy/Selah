# Selah inputs, labels and typography audit

Reviewed 5 December 2026. **Baseline audit. The first cleanup pass was implemented on 5 December 2026; source references below describe the pre-cleanup inventory.**

## Scope and limits

- Scanned all **115 QML files**, the phone remote HTML/JS, guide-topic labels and backend-defined service-cue fields.
- Inventoried **198 input/control declaration sites**, **1417 copy/option bindings**, and **315 text-size declarations**. These are source locations, not counts of simultaneously visible widgets or unique strings. Repeater controls, shared definitions and alternative states are identified.
- This is a source audit, with visibility/instantiation checks. It is not a claim that every runtime/native dialog was manually visited on macOS and Windows.
- User-authored song/Scripture text, downloaded font/Bible names, long-form guide bodies, individual transient backend error messages and native OS file-picker internals are not reproduced. Their UI bindings are inventoried where applicable.
- `PresentSlideList`, `ServiceCueBar`, `ServiceCueDialog` and `ServiceCueActionCard` have no current static instantiation path from Main. Keep them in the source inventory, but do not count their labels as current visible duplicates. `BroadcastScene` is loaded from C++; LibraryStyle/InteractionFeedback are shared singletons.

## Files for filtering

- [Complete copy/input/typography inventory](ui-copy-inventory.json)
- [Recommendations with source evidence](ui-copy-findings.json)
- [Field-by-field placeholder plan](ui-input-prompt-plan.json)
- [Complete readable copy catalog](ui-copy-labels.txt)

## Rules for cleanup

1. One source of truth for each status or global action in the visible workspace.
2. Remove marketing and static instruction text before removing meaningful field roles.
3. Use contextual prompts such as “Select a template…” in empty fields; never “Select this/that”. Keep a real default or current value visible.
4. Retain an accessible name even when a visible label is removed. For paired selectors, numeric controls and filled values that are ambiguous, use a compact in-field/persistent role rather than another long label before the field.
5. Keep errors, missing-media warnings, output state, restore/installation consequences, licensing access and distinctions between staged and live content.
6. Normalize operator UI typography through shared tokens. Do not change authored slide fonts or stage-output text as part of that migration.

## Recommended filters

| Filter | Meaning |
|---|---|
| First pass | Clear redundancy, terminology and shared placeholder/type rules |
| Next pass | Context-sensitive simplification needing visual review |
| Keep | Safety, accessibility, legal attribution, real state and standard menu access |

## Recommendations

| ID | Priority | Area | Action | Current information | Proposed cleanup |
|---|---|---|---|---|---|
| R01 | First pass | Application shell | Remove | Workspace footer instructions: “Prepare your service…”, “Your content…”, “Present · Controls affect the live output” | Remove the instructional left footer. Keep output state, errors, recovery and temporary save/import feedback. |
| R02 | First pass | Design editor | Consolidate | Import / Export in Properties, plus File → Open / Export in the Design toolbar | Keep file commands in the Design File menu and application File menu. Remove them from Properties. |
| R03 | First pass | Design editor | Remove | Properties footer: “Local project” and “Draft” | Remove these two static labels. Keep one accurate save/error indicator in the Design toolbar. |
| R04 | First pass | Libraries | Shorten | “Your lyrics. Every language. Ready for worship.” / “Import once. Reuse across presentations.” / “Your saved presentations…” / “Reusable layouts…” | Keep page titles. Show an explanation only in empty states or help; remove the matching Libraries-bar slogans. |
| R05 | First pass | Libraries | Remove | “songs · On this computer” / “assets · Stored on this computer” / global “Available offline on this computer” | Keep the useful filtered count. Move offline/storage explanation to Help or an info tooltip. |
| R06 | First pass | Templates | Move to details | Template card: “kind · revision N” | Remove revision from cards. Show a type badge only when All is selected; keep revision in details/export metadata. |
| R07 | First pass | Present / Scripture | Consolidate | Scripture “Live: [verse] · Audience on/off” plus Main preview title and global output state | Use the Main monitor for the current output. Keep one clearly labelled staged-verse preview and show local warnings only. |
| R08 | First pass | Present / Scripture | Consolidate | Two “Resume program” buttons | Keep Resume program in the global transport; remove the embedded Scripture duplicate. |
| R09 | First pass | Present | Consolidate | Current cue title in Main monitor, transport and bottom status bar | Keep the title with Main. Use the transport for position/actions and the status bar for output state/errors. |
| R10 | Next pass | Present | Move to details | Plain liveText repeated beneath the live preview | Offer a collapsible Transcript view instead of repeating it by default. |
| R11 | First pass | Present | Consolidate | NDI “Off” in the monitor header and “NDI sender off” in its empty canvas | Keep a single Off badge; use the canvas for a minimal empty-state icon or actionable Configure link. |
| R12 | Next pass | Present | Rename | Stage monitor says “Preview” while stage output is stopped | Use an explicit output-state label such as Off / Preview window / Fullscreen. |
| R13 | First pass | Layer styles | Move to help | “Bound roles match across slides; other text layers match their order.” | Shorten to “Arrange and style each text layer.” Put matching behaviour in a help tooltip. |
| R14 | Next pass | Layer styles | Rename | “Text box backing · alpha supported” | Use “Text background” with a separate opacity control or a clearly labelled alpha channel in the picker. |
| R15 | Next pass | Layer styles | Add context | Font family and font size fields show values without persistent visible labels | Use a compact in-field Font / Size prefix or floating role label, rather than another long preceding label. Retain accessibility names. |
| R16 | First pass | Libraries / Templates | Rename | Layout / Template / All layouts / Edit layout / Apply layout | Use Template / All templates / Edit template / Apply template consistently. Keep Layer style as a distinct live text arrangement. |
| R17 | Next pass | Libraries | Consolidate | Global “Add content to” destination plus per-item “Add to program: [name]” | Keep one global destination control that includes the actual program name; make item actions “Add”. Preserve an explicit alternative-destination menu, not two unexplained selectors. |
| R18 | First pass | Design / Programs / Present | Rename | Present slide / Present from here / Take slide live / Start presenting | Name loading/navigation actions “Open in Present” or “Load from here”; reserve Start/Stop presenting for enabling/disabling outputs and Take live for changing an active live cue. |
| R19 | Next pass | Songs | Shorten | “All sections are shown above. Leave a blank line to start a new slide.” plus per-section chord instructions | Show short hints in empty lyric fields and the first chords session; keep fuller instructions in Help. |
| R20 | Next pass | Songs / Quick Add | Rename | Quick Song / Quick song / New song / Songs | Use sentence case consistently and distinguish “Quick song” from “New song” with one concise initial hint. |
| R21 | Next pass | Programs | Shorten | “Service program” and “Open program” on every program card | Keep title/date and meaningful metadata; remove the generic Service program eyebrow and make Open program a hover/focus affordance. |
| R22 | Next pass | Programs | Shorten | “Section for selected item” | Use “Select a section…” only before a choice; preserve “No section” as a real choice. Keep a compact in-field Section role and the accessibility name. |
| R23 | Next pass | Programs | Move to help | Speaker notes → “Not shown to the audience” | Keep the Speaker notes heading and use a tooltip/initial empty-state hint for visibility behaviour. |
| R24 | Next pass | Media | Move to details | MB size and Image/Video/Audio text on every card | Show size in media details; retain a compact type icon/badge when the All filter is active and preserve Missing warnings. |
| R25 | Next pass | Bible import | Rename | “Holy Bible XML repository” and “Or paste a GitHub / raw XML link from this repository…” | Use “Available Bibles” as the main label; put GitHub/XML link import under Advanced. Keep source attribution available. |
| R26 | Next pass | Fonts | Shorten | “Downloads stay available offline”, per-row “Available offline”, preview fallback explanation, catalog status | Keep each font’s availability and genuine preview/download warnings. Remove generic offline prose and language-fallback explanation from the default ready state. |
| R27 | Next pass | Fonts | Rename | “All languages”, “Devanagari”, “Latin / English” in one filter | Label the filter Script and use consistent subset names; keep language-specific availability warnings. |
| R28 | Next pass | Luma | Move to advanced | Cactus runtime, Needle model, runtime/model paths and repair explanation | Keep one setup status and Download Luma action; keep local runtime/model files in a collapsed Advanced setup. Retain download source/verification details in setup help. |
| R29 | First pass | NDI | Move to advanced | Captured frames / Processed locally / Sent to NDI SDK / capture rate / queue drops / graphics backend | Keep source name, resolution, frame rate, output mode, start/stop and one output status. Put performance/runtime diagnostics under Advanced / Diagnostics. |
| R30 | Next pass | NDI | Rename | “NDI broadcast prototype” and technical capability prose | Title the screen “NDI output”. State supported capabilities in plain language; retain the video-only/audio limitation until it is resolved. |
| R31 | Next pass | Remote control | Consolidate | Server address near network controls and again in both pairing cards | Show the address once in a Copy address control. Keep distinct controller/speaker pairing codes and QR codes. |
| R32 | First pass | Phone remote | Rename | “Default image showing” | Rename the remote status to “Standby media showing”. |
| R33 | Next pass | Phone remote | Consolidate | “SPEAKER VIEW · READ ONLY” and bottom “Read-only speaker view · controls remain with the operator” | Keep the role badge; show the longer explanation only before pairing or in Help. |
| R34 | Next pass | Updates | Consolidate | Close icon plus “Later”, both close the same update dialog | Keep the close control and one contextual primary action; retain Cancel while a download is active. |
| R35 | Next pass | Guides | Shorten | Learn Selah / Guides & walkthroughs / EXPLORE / Always available offline / Interactive walkthrough | Keep Learn Selah, searchable topics and Start/Replay. Reduce decorative/explanatory captions while preserving step count/progress. |
| R36 | First pass | All forms | In-field prompts | Use contextual placeholders instead of redundant labels before fields | Use task-specific empty-state prompts, preserve selected values, and retain Accessible.name. Keep compact in-field/persistent role labels where a value alone is ambiguous. |
| R37 | First pass | All operator UI | Type scale | Central semantic type tokens rather than isolated font.pixelSize values | Add shared metadata/control/body/panel/dialog/page tokens at 12/13/14/16/20/24 logical pixels. Keep stage, font specimens and authored slides independent. Reflow controls rather than shrinking labels to fit. |

## Evidence and context

### R01 — Application shell: Remove

A permanent second explanation of the current workspace adds noise across every screen.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/app/Main.qml:500](../qml/app/Main.qml#L500).

### R02 — Design editor: Consolidate

Both sets call openPresentation/exportPresentation; presentation-wide file commands are unrelated to the selected layer.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/editor/InspectorPanel.qml:94](../qml/editor/InspectorPanel.qml#L94), [qml/workspaces/DesignWorkspaceBar.qml:102](../qml/workspaces/DesignWorkspaceBar.qml#L102).

### R03 — Design editor: Remove

Static status repeats the Design toolbar and global draft explanation without saying whether anything is saved.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/editor/InspectorPanel.qml:560](../qml/editor/InspectorPanel.qml#L560), [qml/editor/InspectorPanel.qml:567](../qml/editor/InspectorPanel.qml#L567), [qml/workspaces/DesignWorkspaceBar.qml:56](../qml/workspaces/DesignWorkspaceBar.qml#L56).

### R04 — Libraries: Shorten

Page subtitles compete with another explanatory line in the Libraries workspace bar. They are onboarding/marketing copy rather than current state.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/SongLibraryPanel.qml:362](../qml/libraries/SongLibraryPanel.qml#L362), [qml/libraries/MediaLibraryPanel.qml:100](../qml/libraries/MediaLibraryPanel.qml#L100), [qml/libraries/CustomSlidesPanel.qml:65](../qml/libraries/CustomSlidesPanel.qml#L65), [qml/workspaces/LibraryWorkspaceBar.qml:97](../qml/workspaces/LibraryWorkspaceBar.qml#L97).

### R05 — Libraries: Remove

The same storage/offline reassurance appears in the library footer and application footer.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/SongLibraryPanel.qml:529](../qml/libraries/SongLibraryPanel.qml#L529), [qml/libraries/MediaLibraryPanel.qml:371](../qml/libraries/MediaLibraryPanel.qml#L371), [qml/app/Main.qml:504](../qml/app/Main.qml#L504).

### R06 — Templates: Move to details

Every card exposes a revision counter that rarely helps choose a design; the category filter already supplies much of the type context.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/templates/TemplateLibraryPanel.qml:431](../qml/templates/TemplateLibraryPanel.qml#L431).

### R07 — Present / Scripture: Consolidate

Repeats live title and output state inside an already dedicated Present screen.

Context: Live/embedded Scripture only. Do not remove the distinction between staged content and current live output.

Sources: [qml/libraries/BibleLibraryPanel.qml:659](../qml/libraries/BibleLibraryPanel.qml#L659), [qml/workspaces/LiveSlideCard.qml:27](../qml/workspaces/LiveSlideCard.qml#L27).

### R08 — Present / Scripture: Consolidate

The Scripture footer and global transport both call outputs.resumeProgram and can be visible together.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/BibleLibraryPanel.qml:968](../qml/libraries/BibleLibraryPanel.qml#L968), [qml/workspaces/PresentTransport.qml:90](../qml/workspaces/PresentTransport.qml#L90).

### R09 — Present: Consolidate

The same title is repeated in three nearby regions, while long song/verse titles consume control space.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/workspaces/LiveSlideCard.qml:27](../qml/workspaces/LiveSlideCard.qml#L27), [qml/workspaces/PresentTransport.qml:76](../qml/workspaces/PresentTransport.qml#L76), [qml/app/Main.qml:519](../qml/app/Main.qml#L519).

### R10 — Present: Move to details

At tall sizes the full words appear once in the rendered Main preview and again as a plain-text transcript.

Context: Only visible when panel.height > 760. Preserve a transcript option for readability/access needs.

Sources: [qml/workspaces/LiveCompositionPanel.qml:233](../qml/workspaces/LiveCompositionPanel.qml#L233).

### R11 — Present: Consolidate

Two statements communicate the same inactive state inside one small monitor.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/workspaces/OutputMonitorCard.qml:85](../qml/workspaces/OutputMonitorCard.qml#L85), [qml/workspaces/OutputMonitorCard.qml:27](../qml/workspaces/OutputMonitorCard.qml#L27).

### R12 — Present: Rename

An internal monitor preview is different from an open external preview window; the label can imply the latter.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/workspaces/OutputMonitorCard.qml:28](../qml/workspaces/OutputMonitorCard.qml#L28).

### R13 — Layer styles: Move to help

Internal matching rules occupy permanent space in the style editor.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/workspaces/TextPresetDialog.qml:196](../qml/workspaces/TextPresetDialog.qml#L196).

### R14 — Layer styles: Rename

“Backing” and “alpha” are technical, and the input does not explain its eight-digit colour order.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/workspaces/TextPresetDialog.qml:403](../qml/workspaces/TextPresetDialog.qml#L403).

### R15 — Layer styles: Add context

The controls have accessibility names, but a sighted user sees only a family name and a number.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/workspaces/TextPresetDialog.qml:303](../qml/workspaces/TextPresetDialog.qml#L303), [qml/workspaces/TextPresetDialog.qml:316](../qml/workspaces/TextPresetDialog.qml#L316).

### R16 — Libraries / Templates: Rename

One reusable design concept has several names across library fields and the picker.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/SongLibraryPanel.qml:823](../qml/libraries/SongLibraryPanel.qml#L823), [qml/libraries/BibleLibraryPanel.qml:836](../qml/libraries/BibleLibraryPanel.qml#L836), [qml/templates/TemplateLibraryPanel.qml:283](../qml/templates/TemplateLibraryPanel.qml#L283), [qml/templates/TemplateLibraryPanel.qml:649](../qml/templates/TemplateLibraryPanel.qml#L649).

### R17 — Libraries: Consolidate

The global control selects Program vs Design; the split button selects a particular program and immediately adds content. They are related but not equivalent.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/workspaces/LibraryWorkspaceBar.qml:59](../qml/workspaces/LibraryWorkspaceBar.qml#L59), [qml/controls/ProgramAddButton.qml:77](../qml/controls/ProgramAddButton.qml#L77).

### R18 — Design / Programs / Present: Rename

These labels mix loading/taking content with enabling output; users cannot infer the consequence from the verb alone.

Context: Review action behaviour before changing labels: Design currently calls takeLive and switches workspace; it does not itself start audience output.

Sources: [qml/workspaces/DesignWorkspaceBar.qml:149](../qml/workspaces/DesignWorkspaceBar.qml#L149), [qml/programs/ProgramEditorHeader.qml:133](../qml/programs/ProgramEditorHeader.qml#L133), [qml/workspaces/PresentTransport.qml:214](../qml/workspaces/PresentTransport.qml#L214).

### R19 — Songs: Shorten

Always-on editing instructions repeat after the user has learned the workflow.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/SongLibraryPanel.qml:768](../qml/libraries/SongLibraryPanel.qml#L768), [qml/libraries/SongSectionsEditor.qml:143](../qml/libraries/SongSectionsEditor.qml#L143).

### R20 — Songs / Quick Add: Rename

Quick creation and full editing are different flows; inconsistent capitalization makes them look like unrelated features.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/SongLibraryPanel.qml:419](../qml/libraries/SongLibraryPanel.qml#L419), [qml/workspaces/QuickAddDialog.qml:66](../qml/workspaces/QuickAddDialog.qml#L66), [qml/libraries/QuickSongDialog.qml:28](../qml/libraries/QuickSongDialog.qml#L28).

### R21 — Programs: Shorten

The Programs screen and clickable card already establish the object and action.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/programs/ProgramCard.qml:67](../qml/programs/ProgramCard.qml#L67), [qml/programs/ProgramCard.qml:171](../qml/programs/ProgramCard.qml#L171).

### R22 — Programs: Shorten

Long permanent label above a selection-driven field.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/programs/ProgramSections.qml:111](../qml/programs/ProgramSections.qml#L111).

### R23 — Programs: Move to help

This explanatory sentence is useful initially but repetitive in every selected item.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/programs/ProgramItemSettings.qml:211](../qml/programs/ProgramItemSettings.qml#L211).

### R24 — Media: Move to details

File size has low value when choosing a background, and type is often established by the filter/preview.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/MediaLibraryPanel.qml:296](../qml/libraries/MediaLibraryPanel.qml#L296), [qml/libraries/MediaLibraryPanel.qml:269](../qml/libraries/MediaLibraryPanel.qml#L269).

### R25 — Bible import: Rename

The primary task is choosing a Bible, but implementation/provider terminology leads the dialog.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/libraries/BibleImportDialog.qml:34](../qml/libraries/BibleImportDialog.qml#L34), [qml/libraries/BibleImportDialog.qml:135](../qml/libraries/BibleImportDialog.qml#L135).

### R26 — Fonts: Shorten

The picker has useful font availability states mixed with permanent implementation explanation.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/fonts/FontPicker.qml:137](../qml/fonts/FontPicker.qml#L137), [qml/fonts/FontPicker.qml:374](../qml/fonts/FontPicker.qml#L374).

### R27 — Fonts: Rename

The list mixes language names with writing-system/subset names, which describes the filter inconsistently.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/fonts/FontPicker.qml:197](../qml/fonts/FontPicker.qml#L197), [qml/fonts/FontPicker.qml:237](../qml/fonts/FontPicker.qml#L237).

### R28 — Luma: Move to advanced

Setup is correctly conditional, but the initial optional-model setup combines a simple download path with developer-oriented local-file setup.

Context: Much of this is already conditional/collapsible. Simplify that state; do not treat all setup labels as always visible.

Sources: [qml/ai/AiAssistantDialog.qml:150](../qml/ai/AiAssistantDialog.qml#L150), [qml/ai/AiAssistantDialog.qml:413](../qml/ai/AiAssistantDialog.qml#L413), [qml/ai/AiAssistantDialog.qml:102](../qml/ai/AiAssistantDialog.qml#L102).

### R29 — NDI: Move to advanced

Diagnostics dominate the ordinary output configuration workflow.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/outputs/NdiPanel.qml:216](../qml/outputs/NdiPanel.qml#L216), [qml/outputs/NdiPanel.qml:277](../qml/outputs/NdiPanel.qml#L277), [qml/outputs/NdiPanel.qml:153](../qml/outputs/NdiPanel.qml#L153).

### R30 — NDI: Rename

The title and capability explanation can be clearer, but the unsupported-audio warning is substantive.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/outputs/NdiPanel.qml:55](../qml/outputs/NdiPanel.qml#L55), [qml/outputs/NdiPanel.qml:294](../qml/outputs/NdiPanel.qml#L294).

### R31 — Remote control: Consolidate

There are useful per-role pairing instructions, but the same address appears several times.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/remote/RemotePanel.qml:71](../qml/remote/RemotePanel.qml#L71), [qml/remote/RemotePanel.qml:180](../qml/remote/RemotePanel.qml#L180).

### R32 — Phone remote: Rename

The desktop now supports image or video Standby media; the remote still uses the old narrower name.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [remote/app.js:58](../remote/app.js#L58).

### R33 — Phone remote: Consolidate

Repeats the same access-role explanation in two places.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [remote/app.js:56](../remote/app.js#L56), [remote/index.html:11](../remote/index.html#L11).

### R34 — Updates: Consolidate

Two dismissal actions with the same result add clutter, particularly when no download is active.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/updates/UpdateDialog.qml:42](../qml/updates/UpdateDialog.qml#L42), [qml/updates/UpdateDialog.qml:124](../qml/updates/UpdateDialog.qml#L124).

### R35 — Guides: Shorten

Several headings and captions explain the guide container rather than the selected task.

Context: Current UI; visibility depends on the screen/state noted in the source.

Sources: [qml/help/UserGuideDialog.qml:94](../qml/help/UserGuideDialog.qml#L94), [qml/help/UserGuideDialog.qml:145](../qml/help/UserGuideDialog.qml#L145), [qml/help/UserGuideDialog.qml:228](../qml/help/UserGuideDialog.qml#L228).

### R36 — All forms: In-field prompts

Selection/search/name fields can describe their task within the field, reducing repeated labels.

Context: Apply the field-by-field policy below; do not replace every label with a disappearing prompt.

Sources: [qml/controls/LibraryCombo.qml:5](../qml/controls/LibraryCombo.qml#L5), [qml/controls/LibraryField.qml:4](../qml/controls/LibraryField.qml#L4).

### R37 — All operator UI: Type scale

315 size declarations use 25 distinct literal sizes across QML; authored output and stage text account for some intentional large values.

Context: Proposed scale; no font sizes changed in this review. Verify at macOS default scaling and Windows 100/125/150/200%.

Sources: [qml/controls/LibraryStyle.qml:17](../qml/controls/LibraryStyle.qml#L17), [docs/ui-design.md:24](../docs/ui-design.md#L24).

## Input placeholder plan

A select control shows a prompt only when genuinely unselected. Existing values such as Original, As supplied, All tags, No section and None/single Bible are meaningful states; do not replace them with instructions. QML ComboBox controls currently use displayText/currentIndex rather than a built-in placeholder, so use an explicit empty-selection display state when implementing.

| Source | Proposed prompt | Label treatment |
|---|---|---|
| [qml/workspaces/PresentProgramPicker.qml:57](../qml/workspaces/PresentProgramPicker.qml#L57) | Select a program… | Remove the preceding Program label only if the field retains a compact Program role when populated; keep selected name/date. |
| [qml/workspaces/LibraryWorkspaceBar.qml:59](../qml/workspaces/LibraryWorkspaceBar.qml#L59) | Choose destination… | One destination selector; selected value includes target type and program title. Do not repeat it on every card. |
| [qml/templates/TemplateSelector.qml:26](../qml/templates/TemplateSelector.qml#L26) | Select a template… | Only if no template/default is selected. Rename valid Automatic layout to Automatic template; do not replace a real default with a fake prompt. |
| [qml/workspaces/LiveCompositionPanel.qml:339](../qml/workspaces/LiveCompositionPanel.qml#L339) | Select a layer style… | Only for empty selection. Original is a real selected style; preserve it. Keep the style group heading once. |
| [qml/workspaces/LiveCompositionPanel.qml:297](../qml/workspaces/LiveCompositionPanel.qml#L297) | Filter by service item… | All lyric cues / All slides are real filter states and remain visible; no extra preceding label. |
| [qml/programs/ProgramSections.qml:111](../qml/programs/ProgramSections.qml#L111) | Select a section… | No section remains a valid state. Use an in-field Section role after selection. |
| [qml/programs/ProgramItemSettings.qml:95](../qml/programs/ProgramItemSettings.qml#L95) | Select an arrangement… | Preserve the As supplied default. Label once as Arrangement or use an in-field role. |
| [qml/libraries/BibleLibraryPanel.qml:465](../qml/libraries/BibleLibraryPanel.qml#L465) | Select primary Bible… | Use a compact persistent/in-field Primary role after selection, because both Bible fields otherwise display edition names. |
| [qml/libraries/BibleLibraryPanel.qml:502](../qml/libraries/BibleLibraryPanel.qml#L502) | Select second Bible (optional)… | Keep a Secondary role once selected; preserve None / single Bible as the valid off state. |
| [qml/libraries/BibleLibraryPanel.qml:517](../qml/libraries/BibleLibraryPanel.qml#L517) | Select a book… | Book picker sits beside chapter/verse navigation; selected book remains visible. |
| [qml/libraries/BibleLibraryPanel.qml:596](../qml/libraries/BibleLibraryPanel.qml#L596) | Search reference or verse text… | No preceding Search label; keep an accessible name and suggestion/error states. |
| [qml/libraries/BibleImportDialog.qml:62](../qml/libraries/BibleImportDialog.qml#L62) | Search Bibles or languages… | No separate search label. |
| [qml/libraries/SongLibraryPanel.qml:404](../qml/libraries/SongLibraryPanel.qml#L404) | Search songs, lyrics or tags… | No separate search label. |
| [qml/libraries/MediaLibraryPanel.qml:135](../qml/libraries/MediaLibraryPanel.qml#L135) | Search media or tags… | No separate search label; retain tag/type filters. |
| [qml/templates/TemplateLibraryPanel.qml:294](../qml/templates/TemplateLibraryPanel.qml#L294) | Search templates… | Already appropriate; do not add another label. |
| [qml/libraries/CustomSlidesPanel.qml:89](../qml/libraries/CustomSlidesPanel.qml#L89) | Search presentations… | Already appropriate; do not add another label. |
| [qml/fonts/FontPicker.qml:158](../qml/fonts/FontPicker.qml#L158) | Search fonts… | No separate search label; rename script filtering consistently. |
| [qml/libraries/SongLibraryPanel.qml:577](../qml/libraries/SongLibraryPanel.qml#L577) | Song title | Keep title as a placeholder; do not duplicate the current title as an adjacent heading. |
| [qml/libraries/SavePresentationDialog.qml:56](../qml/libraries/SavePresentationDialog.qml#L56) | Presentation name | The dialog establishes save context; no extra Name heading is needed. |
| [qml/templates/SaveTemplateDialog.qml:42](../qml/templates/SaveTemplateDialog.qml#L42) | Template name | The dialog establishes template context; ensure an accessible name remains. |
| [qml/workspaces/TextPresetDialog.qml:189](../qml/workspaces/TextPresetDialog.qml#L189) | Layer style name | No separate Name heading. |
| [qml/workspaces/TextPresetDialog.qml:239](../qml/workspaces/TextPresetDialog.qml#L239) | Select a text layer… | Keep a small in-field Layer role; the selected layer name alone can be ambiguous. |
| [qml/workspaces/TextPresetDialog.qml:303](../qml/workspaces/TextPresetDialog.qml#L303) | Font family | Keep an in-field Font prefix after population; font size has its own Size/unit prefix. |
| [qml/libraries/SongTagEditor.qml:90](../qml/libraries/SongTagEditor.qml#L90) | Add a tag… | Already appropriate. Keep existing chips and remove an external Tags label only when the group remains clear. |
| [qml/programs/ProgramItemSettings.qml:229](../qml/programs/ProgramItemSettings.qml#L229) | Speaker notes… | One notes heading or in-field prompt; remove duplicate audience-visibility prose, not the accessible role. |
| [qml/outputs/OutputSpeakerControls.qml:92](../qml/outputs/OutputSpeakerControls.qml#L92) | Message to speaker… | Distinguish this actionable message from saved notes. Keep Send/Clear actions. |
| [qml/libraries/BibleLibraryPanel.qml:903](../qml/libraries/BibleLibraryPanel.qml#L903) | — | This numeric value needs its unit. Move lines/slide into an in-field suffix instead of removing the unit. |
| [qml/remote/RemotePanel.qml:62](../qml/remote/RemotePanel.qml#L62) | Select network interface… | Only before interface selection; keep selected interface/address and actual running state. |

## Proposed operator UI type scale

The current QML has 25 distinct literal sizes: 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 26, 30, 32, 35, 38, 46, 54, 100 and 110. Some large values belong to the stage renderer or font specimens and are intentional. LibraryStyle centralizes font family and colours, but does not yet centralize semantic type sizes.

| Token | Logical size | Use |
|---|---:|---|
| typeMetadata | 12 | Counts, timestamps, units, noncritical supporting text |
| typeControl | 13 | Inputs, buttons, menus and compact card labels |
| typeBody | 14 | Descriptions, errors, readable form text |
| typePanel | 16 | Panel and section titles |
| typeDialog | 20 | Dialog headings |
| typePage | 24 | Workspace/page headings |
| typeMetric | 32 | Timer/pairing-code values where prominence is functional |

- Prefer 400 for body/controls and 500 for headings/active controls. Do not use heavier weight to compensate for low contrast.
- Use semantic token + weight + text colour; stop setting unrelated literal sizes in each file. Reuse one text rhythm per role.
- Keep metadata at least 12 logical pixels in the proposed operator UI scale; do not fit dense cards by reducing text to 9–10.
- Let containers wrap/grow or collapse secondary information. Recheck control heights and elision after changing type.
- Keep OS display scaling distinct from hierarchy. Qt Quick uses device-independent coordinates and handles system DPI; do not multiply UI font sizes by Screen.devicePixelRatio again.
- Verify Windows 100/125/150/200% and macOS default/Retina, plus 1120×760 and wide layouts. Test Hindi/Telugu fallback text. Stage, speaker/NDI content and authored presentation text keep separate scales.
- Existing docs/ui-design.md still describes Arial/10–12px and an earlier visual direction. Update it alongside an approved type-token migration; the current LibraryStyle uses Inter.

## Keep — not redundant

- Repeated Close/Cancel/Save labels in separate dialogs are normal consistency, not duplicated information on one screen.
- Accessible.name / ToolTip.text may repeat visible text and must not be removed merely to reduce a source-string count.
- A native Dialog title plus an overriding custom header is not automatically two rendered headings (for example, Updates has header:null; Guides replaces its header).
- Song section heading vs editable section-name field are mutually exclusive showDetails states.
- Main live monitor vs staged Scripture preview represent different content. Simplify surrounding captions, not this safety distinction.
- Global menu commands and a primary workspace action are deliberate keyboard/discoverability paths. The Properties Import/Export pair is different: it redundantly adds document commands to layer settings.
- Interface sounds and presentation audio are separate controls. Keep their different accessible names/tooltips.
- Restore warnings, stop-output controls, download/verification failures, missing-font/media indicators and NDI capability limitations convey consequences. Keep them clear and contextual.
- License/source links and credits remain available even when moved out of a dense default view.

## Full input/control inventory by area

Shared controls and generated schemas are included. “Context label or inherited control” means inspect the nearby heading/wrapper; it is not automatically an accessibility failure. Dynamic expressions are retained so no runtime string is invented.

### Application shell — 5 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0005 | [qml/app/Main.qml:621](../qml/app/Main.qml#L621) | FileDialog | "Export Selah project" |
| I0006 | [qml/app/Main.qml:632](../qml/app/Main.qml#L632) | FileDialog | "Open Selah project" |
| I0007 | [qml/app/Main.qml:650](../qml/app/Main.qml#L650) | FileDialog | "Import image, video or audio" |
| I0008 | [qml/app/Main.qml:664](../qml/app/Main.qml#L664) | ColorDialog | "Text color" |
| I0009 | [qml/app/Main.qml:673](../qml/app/Main.qml#L673) | ColorDialog | "Canvas background color" |

### Backup / restore — 2 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0010 | [qml/backup/AppBackupDialog.qml:149](../qml/backup/AppBackupDialog.qml#L149) | FileDialog | "Export full Selah backup" |
| I0011 | [qml/backup/AppBackupDialog.qml:160](../qml/backup/AppBackupDialog.qml#L160) | FileDialog | "Choose a full Selah backup" |

### Design editor — 41 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0022 | [qml/editor/CanvasBackgroundControls.qml:58](../qml/editor/CanvasBackgroundControls.qml#L58) | LibraryCombo | [context label or inherited control] |
| I0023 | [qml/editor/CanvasBackgroundControls.qml:121](../qml/editor/CanvasBackgroundControls.qml#L121) | LibraryCombo | [context label or inherited control] |
| I0024 | [qml/editor/CanvasBackgroundControls.qml:149](../qml/editor/CanvasBackgroundControls.qml#L149) | FileDialog | "Choose a canvas background" |
| I0025 | [qml/editor/CanvasBackgroundControls.qml:158](../qml/editor/CanvasBackgroundControls.qml#L158) | ColorField | "Canvas background color" |
| I0026 | [qml/editor/CanvasBackgroundControls.qml:178](../qml/editor/CanvasBackgroundControls.qml#L178) | LibrarySpinBox | "Canvas fill opacity percent" |
| I0027 | [qml/editor/EditorCanvas.qml:168](../qml/editor/EditorCanvas.qml#L168) | RichTextEditor | [context label or inherited control] |
| I0028 | [qml/editor/EditorTransitions.qml:23](../qml/editor/EditorTransitions.qml#L23) | TransitionField | [context label or inherited control] |
| I0029 | [qml/editor/EditorTransitions.qml:36](../qml/editor/EditorTransitions.qml#L36) | TransitionField | [context label or inherited control] |
| I0030 | [qml/editor/GradientFillControls.qml:36](../qml/editor/GradientFillControls.qml#L36) | LibrarySpinBox | "Gradient angle in degrees" |
| I0031 | [qml/editor/GradientFillControls.qml:69](../qml/editor/GradientFillControls.qml#L69) | ColorDialog | "Gradient stop color" |
| I0032 | [qml/editor/GradientFillControls.qml:81](../qml/editor/GradientFillControls.qml#L81) | ColorField | "Gradient stop color" |
| I0033 | [qml/editor/GradientFillControls.qml:92](../qml/editor/GradientFillControls.qml#L92) | LibrarySpinBox | "Gradient stop position" |
| I0034 | [qml/editor/InspectorPanel.qml:175](../qml/editor/InspectorPanel.qml#L175) | InspectorField | "X" |
| I0035 | [qml/editor/InspectorPanel.qml:185](../qml/editor/InspectorPanel.qml#L185) | InspectorField | "Y" |
| I0036 | [qml/editor/InspectorPanel.qml:195](../qml/editor/InspectorPanel.qml#L195) | InspectorField | "W" |
| I0037 | [qml/editor/InspectorPanel.qml:205](../qml/editor/InspectorPanel.qml#L205) | InspectorField | "H" |
| I0038 | [qml/editor/InspectorPanel.qml:226](../qml/editor/InspectorPanel.qml#L226) | InspectorField | "°" |
| I0039 | [qml/editor/InspectorPanel.qml:249](../qml/editor/InspectorPanel.qml#L249) | Switch | [context label or inherited control] |
| I0040 | [qml/editor/InspectorPanel.qml:311](../qml/editor/InspectorPanel.qml#L311) | StudioSelect | [context label or inherited control] |
| I0041 | [qml/editor/InspectorPanel.qml:320](../qml/editor/InspectorPanel.qml#L320) | StudioSelect | "Layer role during live composition" |
| I0042 | [qml/editor/InspectorPanel.qml:456](../qml/editor/InspectorPanel.qml#L456) | Slider | [context label or inherited control] |
| I0043 | [qml/editor/InspectorPanel.qml:517](../qml/editor/InspectorPanel.qml#L517) | StudioSelect | [context label or inherited control] |
| I0044 | [qml/editor/RichTextEditor.qml:7](../qml/editor/RichTextEditor.qml#L7) | TextEdit | [context label or inherited control] |
| I0045 | [qml/editor/SpeakerNotes.qml:42](../qml/editor/SpeakerNotes.qml#L42) | TextField | "Add a note for the speaker…" |
| I0046 | [qml/editor/TextInspector.qml:67](../qml/editor/TextInspector.qml#L67) | LibraryCombo | "Font weight" |
| I0047 | [qml/editor/TextInspector.qml:116](../qml/editor/TextInspector.qml#L116) | InspectorField | "px" |
| I0048 | [qml/editor/TextInspector.qml:175](../qml/editor/TextInspector.qml#L175) | TypeField | "Line height" |
| I0049 | [qml/editor/TextInspector.qml:273](../qml/editor/TextInspector.qml#L273) | TypeField | "Letter spacing" |
| I0050 | [qml/editor/TextInspector.qml:336](../qml/editor/TextInspector.qml#L336) | LibraryCombo | "Text resizing" |
| I0051 | [qml/editor/TextInspector.qml:374](../qml/editor/TextInspector.qml#L374) | InspectorField | "px" |
| I0052 | [qml/editor/TextInspector.qml:395](../qml/editor/TextInspector.qml#L395) | ColorField | "Text color" |
| I0053 | [qml/editor/TextInspector.qml:458](../qml/editor/TextInspector.qml#L458) | TypeField | "Paragraph gap" |
| I0054 | [qml/editor/TextInspector.qml:466](../qml/editor/TextInspector.qml#L466) | TypeField | "First-line indent" |
| I0055 | [qml/editor/TextInspector.qml:502](../qml/editor/TextInspector.qml#L502) | TypeField | "List indent" |
| I0056 | [qml/editor/TextInspector.qml:628](../qml/editor/TextInspector.qml#L628) | TypeField | "Weight · wght" |
| I0057 | [qml/editor/TextInspector.qml:635](../qml/editor/TextInspector.qml#L635) | TypeField | "Width · wdth" |
| I0058 | [qml/editor/TextInspector.qml:646](../qml/editor/TextInspector.qml#L646) | TypeField | "Optical size · opsz" |
| I0059 | [qml/editor/TextInspector.qml:653](../qml/editor/TextInspector.qml#L653) | TypeField | "Slant · slnt" |
| I0060 | [qml/editor/TextInspector.qml:668](../qml/editor/TextInspector.qml#L668) | LibraryField | "OpenType tag" |
| I0061 | [qml/editor/TextInspector.qml:677](../qml/editor/TextInspector.qml#L677) | InspectorField | [context label or inherited control] |
| I0062 | [qml/editor/TextInspector.qml:818](../qml/editor/TextInspector.qml#L818) | InspectorField | typeField.caption |

### Fonts — 3 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0063 | [qml/fonts/FontPicker.qml:111](../qml/fonts/FontPicker.qml#L111) | LibraryTextArea | panel.catalog.licenseText(panel.selectedFamily) |
| I0064 | [qml/fonts/FontPicker.qml:153](../qml/fonts/FontPicker.qml#L153) | LibraryField | "Search font families…" |
| I0065 | [qml/fonts/FontPicker.qml:193](../qml/fonts/FontPicker.qml#L193) | LibraryCombo | [context label or inherited control] |

### Guides — 2 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0066 | [qml/help/UserGuideDialog.qml:128](../qml/help/UserGuideDialog.qml#L128) | LibraryField | "Find a guide…" |
| I0067 | [qml/help/UserGuideDialog.qml:323](../qml/help/UserGuideDialog.qml#L323) | TextArea | guide.readingHtml |

### Libraries — 37 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0068 | [qml/libraries/BibleImportDialog.qml:58](../qml/libraries/BibleImportDialog.qml#L58) | LibraryField | "Search languages or translations…" |
| I0069 | [qml/libraries/BibleImportDialog.qml:131](../qml/libraries/BibleImportDialog.qml#L131) | LibraryField | "Or paste a GitHub / raw XML link from this repository…" |
| I0070 | [qml/libraries/BibleImportDialog.qml:178](../qml/libraries/BibleImportDialog.qml#L178) | FileDialog | "Import Bible JSON or XML" |
| I0071 | [qml/libraries/BibleLibraryPanel.qml:458](../qml/libraries/BibleLibraryPanel.qml#L458) | LibraryCombo | "Bible translation" |
| I0072 | [qml/libraries/BibleLibraryPanel.qml:495](../qml/libraries/BibleLibraryPanel.qml#L495) | LibraryCombo | "Second Bible translation" |
| I0073 | [qml/libraries/BibleLibraryPanel.qml:510](../qml/libraries/BibleLibraryPanel.qml#L510) | LibraryCombo | "Bible book" |
| I0074 | [qml/libraries/BibleLibraryPanel.qml:533](../qml/libraries/BibleLibraryPanel.qml#L533) | ScriptureNumberGrid | [context label or inherited control] |
| I0075 | [qml/libraries/BibleLibraryPanel.qml:560](../qml/libraries/BibleLibraryPanel.qml#L560) | ScriptureNumberGrid | [context label or inherited control] |
| I0076 | [qml/libraries/BibleLibraryPanel.qml:590](../qml/libraries/BibleLibraryPanel.qml#L590) | LibraryField | "Find a passage or search this translation…" |
| I0077 | [qml/libraries/BibleLibraryPanel.qml:908](../qml/libraries/BibleLibraryPanel.qml#L908) | LibrarySpinBox | [context label or inherited control] |
| I0078 | [qml/libraries/CustomSlidesPanel.qml:84](../qml/libraries/CustomSlidesPanel.qml#L84) | LibraryField | "Search presentations…" |
| I0079 | [qml/libraries/MediaLibraryPanel.qml:130](../qml/libraries/MediaLibraryPanel.qml#L130) | LibraryField | "Search names or tags…" |
| I0080 | [qml/libraries/MediaLibraryPanel.qml:138](../qml/libraries/MediaLibraryPanel.qml#L138) | MediaTagFilter | [context label or inherited control] |
| I0081 | [qml/libraries/MediaPreviewDialog.qml:191](../qml/libraries/MediaPreviewDialog.qml#L191) | Slider | [context label or inherited control] |
| I0082 | [qml/libraries/MediaTagFilter.qml:4](../qml/libraries/MediaTagFilter.qml#L4) | LibraryCombo | "Filter media by tag" |
| I0083 | [qml/libraries/QuickSongDialog.qml:49](../qml/libraries/QuickSongDialog.qml#L49) | LibraryField | "Quick Song name" |
| I0084 | [qml/libraries/QuickSongDialog.qml:68](../qml/libraries/QuickSongDialog.qml#L68) | LibraryTextArea | "Quick Song lyrics" |
| I0085 | [qml/libraries/SavePresentationDialog.qml:51](../qml/libraries/SavePresentationDialog.qml#L51) | LibraryField | "Presentation name" |
| I0086 | [qml/libraries/SongLanguageCombo.qml:4](../qml/libraries/SongLanguageCombo.qml#L4) | LibraryCombo | optional ? "Second language (optional)" : "Primary language" |
| I0087 | [qml/libraries/SongLibraryPanel.qml:279](../qml/libraries/SongLibraryPanel.qml#L279) | FileDialog | "Import song or ChordPro" |
| I0088 | [qml/libraries/SongLibraryPanel.qml:292](../qml/libraries/SongLibraryPanel.qml#L292) | FileDialog | "Export song" |
| I0089 | [qml/libraries/SongLibraryPanel.qml:320](../qml/libraries/SongLibraryPanel.qml#L320) | LibraryField | "Name, e.g. Sunday or acoustic" |
| I0090 | [qml/libraries/SongLibraryPanel.qml:399](../qml/libraries/SongLibraryPanel.qml#L399) | LibraryField | "Search title, lyrics or tags…" |
| I0091 | [qml/libraries/SongLibraryPanel.qml:426](../qml/libraries/SongLibraryPanel.qml#L426) | LibraryCombo | "Filter songs by tag" |
| I0092 | [qml/libraries/SongLibraryPanel.qml:572](../qml/libraries/SongLibraryPanel.qml#L572) | LibraryField | "Song title" |
| I0093 | [qml/libraries/SongLibraryPanel.qml:612](../qml/libraries/SongLibraryPanel.qml#L612) | SongLanguageCombo | [context label or inherited control] |
| I0094 | [qml/libraries/SongLibraryPanel.qml:632](../qml/libraries/SongLibraryPanel.qml#L632) | SongLanguageCombo | [context label or inherited control] |
| I0095 | [qml/libraries/SongLibraryPanel.qml:681](../qml/libraries/SongLibraryPanel.qml#L681) | LibraryField | "Credits and copyright" |
| I0096 | [qml/libraries/SongLibraryPanel.qml:730](../qml/libraries/SongLibraryPanel.qml#L730) | LibraryField | "Song key" |
| I0097 | [qml/libraries/SongLibraryPanel.qml:792](../qml/libraries/SongLibraryPanel.qml#L792) | LibraryCombo | [context label or inherited control] |
| I0098 | [qml/libraries/SongLibraryPanel.qml:868](../qml/libraries/SongLibraryPanel.qml#L868) | LibrarySpinBox | [context label or inherited control] |
| I0099 | [qml/libraries/SongOrderEditor.qml:40](../qml/libraries/SongOrderEditor.qml#L40) | LibraryCombo | "Add a section to the song order" |
| I0100 | [qml/libraries/SongSectionsEditor.qml:122](../qml/libraries/SongSectionsEditor.qml#L122) | LibraryField | "Section name" |
| I0101 | [qml/libraries/SongSectionsEditor.qml:131](../qml/libraries/SongSectionsEditor.qml#L131) | LibraryField | "Stage cue, e.g. Repeat chorus / Instrumental" |
| I0102 | [qml/libraries/SongSectionsEditor.qml:176](../qml/libraries/SongSectionsEditor.qml#L176) | LibraryTextArea | "Write the lyrics for "                                              + card.payload.label.toLowerCase() + "…" |
| I0103 | [qml/libraries/SongSectionsEditor.qml:211](../qml/libraries/SongSectionsEditor.qml#L211) | LibraryTextArea | "Matching translation…" |
| I0104 | [qml/libraries/SongTagEditor.qml:85](../qml/libraries/SongTagEditor.qml#L85) | LibraryField | editor.accessibleLabel |

### Luma — 4 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0001 | [qml/ai/AiAssistantDialog.qml:239](../qml/ai/AiAssistantDialog.qml#L239) | LibraryCombo | [context label or inherited control] |
| I0002 | [qml/ai/AiAssistantDialog.qml:254](../qml/ai/AiAssistantDialog.qml#L254) | LibraryField | dialog.searchScope === "songs" ? "Find songs about grace" : |
| I0003 | [qml/ai/AiAssistantDialog.qml:410](../qml/ai/AiAssistantDialog.qml#L410) | FileDialog | "Choose Cactus runtime" |
| I0004 | [qml/ai/AiAssistantDialog.qml:418](../qml/ai/AiAssistantDialog.qml#L418) | FileDialog | "Choose Needle model" |

### Outputs / cues / stage — 39 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0105 | [qml/outputs/NdiPanel.qml:39](../qml/outputs/NdiPanel.qml#L39) | FileDialog | "Choose the installed NDI runtime library" |
| I0106 | [qml/outputs/NdiPanel.qml:90](../qml/outputs/NdiPanel.qml#L90) | TextField | "NDI source name" |
| I0107 | [qml/outputs/NdiPanel.qml:111](../qml/outputs/NdiPanel.qml#L111) | Choice | [context label or inherited control] |
| I0108 | [qml/outputs/NdiPanel.qml:118](../qml/outputs/NdiPanel.qml#L118) | Choice | [context label or inherited control] |
| I0109 | [qml/outputs/NdiPanel.qml:125](../qml/outputs/NdiPanel.qml#L125) | Choice | [context label or inherited control] |
| I0110 | [qml/outputs/NdiPanel.qml:311](../qml/outputs/NdiPanel.qml#L311) | ComboBox | [context label or inherited control] |
| I0111 | [qml/outputs/OutputDisplayCard.qml:77](../qml/outputs/OutputDisplayCard.qml#L77) | LibraryCombo | card.role === "audience" ? "Audience fullscreen display" : |
| I0112 | [qml/outputs/OutputSpeakerControls.qml:86](../qml/outputs/OutputSpeakerControls.qml#L86) | LibraryField | "Speaker message" |
| I0113 | [qml/outputs/OutputSpeakerControls.qml:154](../qml/outputs/OutputSpeakerControls.qml#L154) | LibrarySpinBox | "Countdown minutes" |
| I0114 | [qml/outputs/ServiceCueActionCard.qml:106](../qml/outputs/ServiceCueActionCard.qml#L106) | LibraryCombo | field.modelData.label |
| I0115 | [qml/outputs/ServiceCueActionCard.qml:119](../qml/outputs/ServiceCueActionCard.qml#L119) | LibrarySpinBox | field.modelData.label |
| I0116 | [qml/outputs/ServiceCueActionCard.qml:130](../qml/outputs/ServiceCueActionCard.qml#L130) | LibraryField | field.modelData.label |
| I0117 | [qml/outputs/ServiceCueDialog.qml:83](../qml/outputs/ServiceCueDialog.qml#L83) | LibraryCombo | "Cue to edit" |
| I0118 | [qml/outputs/ServiceCueDialog.qml:102](../qml/outputs/ServiceCueDialog.qml#L102) | LibraryField | "Cue name" |
| I0119 | [qml/outputs/ServiceCueDialog.qml:158](../qml/outputs/ServiceCueDialog.qml#L158) | LibraryCombo | "Action type to add" |
| I0120 | [qml/outputs/ServiceCueDialog.qml:243](../qml/outputs/ServiceCueDialog.qml#L243) | FileDialog | "Choose cue asset" |
| I0174 | [src/outputs/ServiceCueActions.cpp:33](../src/outputs/ServiceCueActions.cpp#L33) | Service cue schema field | View |
| I0175 | [src/outputs/ServiceCueActions.cpp:36](../src/outputs/ServiceCueActions.cpp#L36) | Service cue schema field | Content |
| I0176 | [src/outputs/ServiceCueActions.cpp:39](../src/outputs/ServiceCueActions.cpp#L39) | Service cue schema field | Audio |
| I0177 | [src/outputs/ServiceCueActions.cpp:42](../src/outputs/ServiceCueActions.cpp#L42) | Service cue schema field | Playback |
| I0178 | [src/outputs/ServiceCueActions.cpp:45](../src/outputs/ServiceCueActions.cpp#L45) | Service cue schema field | Timer |
| I0179 | [src/outputs/ServiceCueActions.cpp:46](../src/outputs/ServiceCueActions.cpp#L46) | Service cue schema field | Minutes |
| I0180 | [src/outputs/ServiceCueActions.cpp:49](../src/outputs/ServiceCueActions.cpp#L49) | Service cue schema field | Message |
| I0181 | [src/outputs/ServiceCueActions.cpp:52](../src/outputs/ServiceCueActions.cpp#L52) | Service cue schema field | Slide number |
| I0182 | [src/outputs/ServiceCueActions.cpp:55](../src/outputs/ServiceCueActions.cpp#L55) | Service cue schema field | Loaded service item |
| I0183 | [src/outputs/ServiceCueActions.cpp:58](../src/outputs/ServiceCueActions.cpp#L58) | Service cue schema field | Effect |
| I0184 | [src/outputs/ServiceCueActions.cpp:60](../src/outputs/ServiceCueActions.cpp#L60) | Service cue schema field | Duration (ms) |
| I0185 | [src/outputs/ServiceCueActions.cpp:63](../src/outputs/ServiceCueActions.cpp#L63) | Service cue schema field | Image |
| I0186 | [src/outputs/ServiceCueActions.cpp:66](../src/outputs/ServiceCueActions.cpp#L66) | Service cue schema field | Audio file |
| I0187 | [src/outputs/ServiceCueActions.cpp:69](../src/outputs/ServiceCueActions.cpp#L69) | Service cue schema field | Output |
| I0188 | [src/outputs/ServiceCueActions.cpp:70](../src/outputs/ServiceCueActions.cpp#L70) | Service cue schema field | Action |
| I0189 | [src/outputs/ServiceCueActions.cpp:73](../src/outputs/ServiceCueActions.cpp#L73) | Service cue schema field | Wait (ms) |
| I0190 | [src/outputs/ServiceCueActions.cpp:76](../src/outputs/ServiceCueActions.cpp#L76) | Service cue schema field | URL |
| I0191 | [src/outputs/ServiceCueActions.cpp:77](../src/outputs/ServiceCueActions.cpp#L77) | Service cue schema field | Method |
| I0192 | [src/outputs/ServiceCueActions.cpp:78](../src/outputs/ServiceCueActions.cpp#L78) | Service cue schema field | JSON body |
| I0193 | [src/outputs/ServiceCueActions.cpp:81](../src/outputs/ServiceCueActions.cpp#L81) | Service cue schema field | Destination IP |
| I0194 | [src/outputs/ServiceCueActions.cpp:82](../src/outputs/ServiceCueActions.cpp#L82) | Service cue schema field | Port |
| I0195 | [src/outputs/ServiceCueActions.cpp:83](../src/outputs/ServiceCueActions.cpp#L83) | Service cue schema field | OSC address |
| I0196 | [src/outputs/ServiceCueActions.cpp:84](../src/outputs/ServiceCueActions.cpp#L84) | Service cue schema field | Arguments (JSON array) |

### Phone remote — 2 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0197 | [remote/index.html:6](../remote/index.html#L6) | input | name |
| I0198 | [remote/index.html:6](../remote/index.html#L6) | input | code |

### Programs — 12 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0121 | [qml/programs/ProgramBrowser.qml:65](../qml/programs/ProgramBrowser.qml#L65) | LibraryField | "Search programs" |
| I0122 | [qml/programs/ProgramDetailsDialog.qml:35](../qml/programs/ProgramDetailsDialog.qml#L35) | LibraryField | "Program name" |
| I0123 | [qml/programs/ProgramDetailsDialog.qml:48](../qml/programs/ProgramDetailsDialog.qml#L48) | LibraryField | "Service date" |
| I0124 | [qml/programs/ProgramItemSettings.qml:89](../qml/programs/ProgramItemSettings.qml#L89) | LibraryCombo | "Song arrangement" |
| I0125 | [qml/programs/ProgramItemSettings.qml:184](../qml/programs/ProgramItemSettings.qml#L184) | TransitionField | [context label or inherited control] |
| I0126 | [qml/programs/ProgramItemSettings.qml:224](../qml/programs/ProgramItemSettings.qml#L224) | TextArea | "Add notes for the speaker…" |
| I0127 | [qml/programs/ProgramPanel.qml:216](../qml/programs/ProgramPanel.qml#L216) | FileDialog | "Add a Selah presentation" |
| I0128 | [qml/programs/ProgramPanel.qml:225](../qml/programs/ProgramPanel.qml#L225) | FileDialog | "Export program" |
| I0129 | [qml/programs/ProgramPanel.qml:236](../qml/programs/ProgramPanel.qml#L236) | FileDialog | "Export portable program with media" |
| I0130 | [qml/programs/ProgramPanel.qml:247](../qml/programs/ProgramPanel.qml#L247) | FileDialog | "Import program" |
| I0131 | [qml/programs/ProgramSections.qml:36](../qml/programs/ProgramSections.qml#L36) | LibraryField | "Section name" |
| I0132 | [qml/programs/ProgramSections.qml:117](../qml/programs/ProgramSections.qml#L117) | LibraryCombo | "Section for selected service item" |

### Remote control — 1 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0133 | [qml/remote/RemotePanel.qml:59](../qml/remote/RemotePanel.qml#L59) | LibraryCombo | [context label or inherited control] |

### Shared controls — 10 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0012 | [qml/controls/ColorField.qml:4](../qml/controls/ColorField.qml#L4) | LibraryField | label + " hex value" |
| I0013 | [qml/controls/InspectorField.qml:83](../qml/controls/InspectorField.qml#L83) | TextField | field.caption |
| I0014 | [qml/controls/LibraryCombo.qml:5](../qml/controls/LibraryCombo.qml#L5) | ComboBox | [context label or inherited control] |
| I0015 | [qml/controls/LibraryField.qml:4](../qml/controls/LibraryField.qml#L4) | TextField | [context label or inherited control] |
| I0016 | [qml/controls/LibrarySpinBox.qml:5](../qml/controls/LibrarySpinBox.qml#L5) | SpinBox | [context label or inherited control] |
| I0017 | [qml/controls/LibrarySpinBox.qml:41](../qml/controls/LibrarySpinBox.qml#L41) | TextInput | control.textFromValue(control.value, control.locale) |
| I0018 | [qml/controls/LibraryTextArea.qml:4](../qml/controls/LibraryTextArea.qml#L4) | TextArea | [context label or inherited control] |
| I0019 | [qml/controls/StudioSelect.qml:5](../qml/controls/StudioSelect.qml#L5) | ComboBox | [context label or inherited control] |
| I0020 | [qml/controls/TransitionField.qml:117](../qml/controls/TransitionField.qml#L117) | LibraryCombo | "Slide transition" |
| I0021 | [qml/controls/TransitionField.qml:139](../qml/controls/TransitionField.qml#L139) | LibrarySpinBox | "Transition duration in milliseconds" |

### Templates — 8 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0134 | [qml/templates/SaveTemplateDialog.qml:38](../qml/templates/SaveTemplateDialog.qml#L38) | LibraryField | "Template name" |
| I0135 | [qml/templates/SaveTemplateDialog.qml:45](../qml/templates/SaveTemplateDialog.qml#L45) | LibraryCombo | [context label or inherited control] |
| I0136 | [qml/templates/TemplateLibraryPanel.qml:99](../qml/templates/TemplateLibraryPanel.qml#L99) | FileDialog | "Import template" |
| I0137 | [qml/templates/TemplateLibraryPanel.qml:108](../qml/templates/TemplateLibraryPanel.qml#L108) | FileDialog | "Export template" |
| I0138 | [qml/templates/TemplateLibraryPanel.qml:133](../qml/templates/TemplateLibraryPanel.qml#L133) | LibraryField | "Template name" |
| I0139 | [qml/templates/TemplateLibraryPanel.qml:140](../qml/templates/TemplateLibraryPanel.qml#L140) | LibraryCombo | [context label or inherited control] |
| I0140 | [qml/templates/TemplateLibraryPanel.qml:290](../qml/templates/TemplateLibraryPanel.qml#L290) | LibraryField | "Search templates…" |
| I0141 | [qml/templates/TemplateSelector.qml:4](../qml/templates/TemplateSelector.qml#L4) | LibraryCombo | [context label or inherited control] |

### Workspaces / Present — 32 declaration sites

| ID | Source | Control | Current label / prompt |
|---|---|---|---|
| I0142 | [qml/workspaces/LibraryWorkspaceBar.qml:67](../qml/workspaces/LibraryWorkspaceBar.qml#L67) | LibraryCombo | [context label or inherited control] |
| I0143 | [qml/workspaces/LiveCompositionPanel.qml:173](../qml/workspaces/LiveCompositionPanel.qml#L173) | LibraryCombo | "Lyric motion" |
| I0144 | [qml/workspaces/LiveCompositionPanel.qml:187](../qml/workspaces/LiveCompositionPanel.qml#L187) | LibraryCombo | "Lyric motion duration" |
| I0145 | [qml/workspaces/LiveCompositionPanel.qml:288](../qml/workspaces/LiveCompositionPanel.qml#L288) | LibraryCombo | panel.composing ? "Filter lyric cues by service item" : |
| I0146 | [qml/workspaces/LiveCompositionPanel.qml:303](../qml/workspaces/LiveCompositionPanel.qml#L303) | CueViewToggle | [context label or inherited control] |
| I0147 | [qml/workspaces/LiveCompositionPanel.qml:330](../qml/workspaces/LiveCompositionPanel.qml#L330) | LibraryCombo | "Live layer style" |
| I0148 | [qml/workspaces/LiveCompositionPanel.qml:584](../qml/workspaces/LiveCompositionPanel.qml#L584) | LibraryField | "Search composition backgrounds" |
| I0149 | [qml/workspaces/LiveCompositionPanel.qml:594](../qml/workspaces/LiveCompositionPanel.qml#L594) | MediaTagFilter | [context label or inherited control] |
| I0150 | [qml/workspaces/PresentImagePanel.qml:18](../qml/workspaces/PresentImagePanel.qml#L18) | FileDialog | "Choose standby media" |
| I0151 | [qml/workspaces/PresentProgramPicker.qml:42](../qml/workspaces/PresentProgramPicker.qml#L42) | LibraryCombo | "Program to present" |
| I0152 | [qml/workspaces/PresentSlideList.qml:116](../qml/workspaces/PresentSlideList.qml#L116) | CueViewToggle | [context label or inherited control] |
| I0153 | [qml/workspaces/QuickAddBrowser.qml:39](../qml/workspaces/QuickAddBrowser.qml#L39) | LibraryField | browser.section === "songs" ? "Search song names or lyrics…" : |
| I0154 | [qml/workspaces/QuickAddDialog.qml:127](../qml/workspaces/QuickAddDialog.qml#L127) | LibraryCombo | [context label or inherited control] |
| I0155 | [qml/workspaces/QuickAddDialog.qml:149](../qml/workspaces/QuickAddDialog.qml#L149) | LibraryCombo | [context label or inherited control] |
| I0156 | [qml/workspaces/QuickAddDialog.qml:170](../qml/workspaces/QuickAddDialog.qml#L170) | LibraryField | "John 3:16–18" |
| I0157 | [qml/workspaces/QuickAddDialog.qml:211](../qml/workspaces/QuickAddDialog.qml#L211) | LibraryField | dialog.section === "quickSong" ? "Song name" : "Title" |
| I0158 | [qml/workspaces/QuickAddDialog.qml:226](../qml/workspaces/QuickAddDialog.qml#L226) | LibraryTextArea | dialog.section === "quickSong" ? "Paste lyrics…" : |
| I0159 | [qml/workspaces/QuickAddDialog.qml:237](../qml/workspaces/QuickAddDialog.qml#L237) | LibraryField | "Tags (optional)" |
| I0160 | [qml/workspaces/QuickAddDialog.qml:246](../qml/workspaces/QuickAddDialog.qml#L246) | SongLanguageCombo | [context label or inherited control] |
| I0161 | [qml/workspaces/QuickAddDialog.qml:406](../qml/workspaces/QuickAddDialog.qml#L406) | FileDialog | "Choose an image, video or audio" |
| I0162 | [qml/workspaces/QuickAddDialog.qml:416](../qml/workspaces/QuickAddDialog.qml#L416) | FileDialog | "Choose a Selah presentation" |
| I0163 | [qml/workspaces/TextPresetDialog.qml:185](../qml/workspaces/TextPresetDialog.qml#L185) | LibraryField | "Layer style name" |
| I0164 | [qml/workspaces/TextPresetDialog.qml:234](../qml/workspaces/TextPresetDialog.qml#L234) | LibraryCombo | "Text layer to style" |
| I0165 | [qml/workspaces/TextPresetDialog.qml:281](../qml/workspaces/TextPresetDialog.qml#L281) | SpinBox | "Layer " + parent.modelData.label |
| I0166 | [qml/workspaces/TextPresetDialog.qml:300](../qml/workspaces/TextPresetDialog.qml#L300) | LibraryField | "Layer font family" |
| I0167 | [qml/workspaces/TextPresetDialog.qml:311](../qml/workspaces/TextPresetDialog.qml#L311) | SpinBox | "Layer font size" |
| I0168 | [qml/workspaces/TextPresetDialog.qml:354](../qml/workspaces/TextPresetDialog.qml#L354) | LibraryCombo | "Layer horizontal alignment" |
| I0169 | [qml/workspaces/TextPresetDialog.qml:367](../qml/workspaces/TextPresetDialog.qml#L367) | LibraryCombo | "Layer vertical alignment" |
| I0170 | [qml/workspaces/TextPresetDialog.qml:416](../qml/workspaces/TextPresetDialog.qml#L416) | ColorField | parent.modelData.label |
| I0171 | [qml/workspaces/TextPresetDialog.qml:432](../qml/workspaces/TextPresetDialog.qml#L432) | CheckBox | "Text shadow" |
| I0172 | [qml/workspaces/TextPresetDialog.qml:488](../qml/workspaces/TextPresetDialog.qml#L488) | Slider | parent.modelData.label |
| I0173 | [qml/workspaces/TextPresetDialog.qml:554](../qml/workspaces/TextPresetDialog.qml#L554) | ColorDialog | [context label or inherited control] |

## Implementation order after filtering

1. Remove R01–R06 and the confirmed same-screen duplicates R08/R09/R11.
2. Adopt terminology/actions R16/R18/R32 and the R36 field-prompt rules.
3. Add semantic type tokens R37, migrate shared controls first, then page-specific text.
4. Review denser dialogs (NDI, Luma, font picker, layer styles) and apply selected Next pass recommendations.
5. Verify actual visibility, keyboard/screen-reader names and layout at Windows 125% and 1120×760 before claiming completion.

## Guidance checked

- [W3C WAI: labeling controls](https://www.w3.org/WAI/tutorials/forms/labels/) — fields need understandable roles; a visible label can be hidden when context makes the purpose clear, while preserving an accessible name. These web principles guide the equivalent QML treatment; this audit does not claim WCAG conformance.
- [Qt 6 High DPI](https://doc.qt.io/qt-6/highdpi.html) — device-independent coordinates, automatic platform scaling and separate handling of raster assets.

## Applied cleanup pass — 5 December 2026

- Removed generic workspace footer instructions, duplicate Properties file commands, static inspector Local project/Draft labels, library slogans/storage suffixes, Scripture live-status/Resume duplicates, and redundant current titles.
- Template cards show category in All without revision counters. Normalized Template terminology, Quick song casing and the remote Standby media status.
- Renamed loading/navigation actions Open in Present; retained explicit Start/Stop presenting.
- Added accessible select prompts and compact in-field Template/Arrangement/Section roles, preserving valid defaults.
- Centralized the operator UI type scale in LibraryStyle, migrated literal UI sizes, and increased shared controls to 32 logical pixels. Authored slides, stage rendering and font specimens remain independent.
- NDI performance diagnostics are collapsed and scrollable; unsupported-capability warnings remain visible. Reduced decorative guide captions and duplicate Updates dismissal.
- Context-sensitive next-pass items remain in the baseline recommendations; this pass does not remove legal/source information or redesign the library destination workflow.
