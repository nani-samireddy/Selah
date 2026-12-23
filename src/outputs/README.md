# Live output and routing

`OutputManager` owns the live snapshot, navigation, screen assignments and independent audience/stage controls. QML output windows render that state without taking ownership of the editor.

Protect the operator display, cancel stale deferred fullscreen transitions and hide disconnected outputs. Screen routing is asynchronous; do not assume showFullScreen alone chooses the correct macOS screen.

See [architecture](../../docs/architecture.md), [coding standards](../../docs/coding-standards.md) and the corresponding model/smoke cases under [tests](../../tests/README.md).

`DefaultImage` validates and copies a still image into managed profile storage. `OutputManager`
keeps the prepared preference separate from its active standby layer. `audienceElements`,
`audienceBackground` and `audienceAmbientOpacity` feed physical/NDI output; `liveElements` and the
live snapshot still describe the underlying program for stage notes and navigation. Configuration
only emits state changes; showing/resuming emits live changes without changing the snapshot ID.
Blackout remains independent and takes priority over standby. Do not implement standby by taking
a one-slide replacement snapshot: that would discard service navigation and remote continuity.

## Spontaneous additions

`QuickAddController` stages previews using the existing content factories, saved
libraries and installed Bibles. It never receives an editor or ProgramStore.
Search, draft editing and previews cannot replace the live snapshot. Quick Song
and text drafts, plus translation choices, are bounded and stored in profile
preferences; saving to a library requires a separate operator action.

`OutputManager::addQuickSlides` inserts a distinct, labeled group into the loaded
session. Queue insertion preserves the current index, playback, blackout and
clear-text state, and does not prepare a transition. Present now navigates to the
new group and keeps a return index. Resume restores that position; for queued
content reached by normal navigation it goes to the next original item. Loading
a program replaces this session queue. Additions are not written to saved
programs or restored as active output on relaunch.

Unit checks cover insertion boundaries/order, resume, exact scripture, draft
splitting and explicit library saving. `--quick-add-smoke <folder>` checks the QML
preview/present/resume/queue flow and captures the compact editor strip.

## Live composition

`OutputComposition.cpp` owns a session-only pinned background and lyric-motion
settings. `Present → Live composition` provides separate cue banks for the
loaded program's text slides and the managed media catalog. Taking a lyric cue
only navigates the immutable live snapshot. It does not write to ProgramStore,
a template or the editor. Image/video background cues are silent and looping;
reselecting the current source preserves its layer identity.

`AudienceRenderer` renders the pinned background outside the alternating lyric
textures. The existing shared transition clock animates only the foreground in
this mode. Clear text animates the lyrics away; blackout, standby and stop retain
their immediate behavior. Stage notes and chords continue to follow the underlying
program slide. Optional composition fields in the recovery snapshot preserve the
background/motion without enabling outputs or media after recovery. Ordinary slide
mode and legacy recovery files keep their existing semantics.

Run `--composition-smoke <local-video> <capture-folder>` for a real GPU/video
check of decoder identity, advancing frames during lyric cues, clear text,
rapid navigation, blackout and stop, plus captures of the cue-bank UI.
