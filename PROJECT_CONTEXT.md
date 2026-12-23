# Selah / Church Deck: recovery context

Recorded 23 December 2026 for restoring work after a laptop reset. Read this first in a new assistant session, then consult the current repository and linked documents. Historical chat statements can be stale; repository state and dated validation take precedence.

## Project and checkout

Native cross-platform church presentation app with songs, Bible passages, media, custom slides, templates, prepared programs, audience/speaker outputs and remote controls.

- Repository: https://github.com/nani-samireddy/Selah
- Restore branch: `main`
- Original checkout: `/Users/samireddynani/projects/church-deck`
- Starting point before the recovery commit: `1cdec80`
- Stack: C++20, Qt Quick/QML, CMake/Ninja; developed on macOS Apple Silicon with Qt 6.12. Optional local Luma assistance and whisper.cpp speech recognition.

## Current work and decisions

This recovery commit collects live composition/output controls, curated template packs and motion assets, media tagging, UI/copy improvements, multilingual book matching and offline spoken-Scripture listening.
The latest listener work repairs short-phrase buffering and repeated words, retries Telugu/English decoding, and shows Last heard text. Synthetic English/Telugu audio passed historically; real microphone/mixer accuracy remains an acceptance task.
Preserve the separation between editor drafts, prepared programs, and live snapshots. Editing a draft must not silently alter live outputs. Listening and AI remain optional and initially off.

## Development and verification

```sh
cmake --preset dev
cmake --build build -j 4
ctest --test-dir build --output-on-failure
python3 scripts/format.py --check
cmake --build build --target church-deck_qmllint
```

23 December 2026: existing development build succeeded; CTest model suite passed; QML lint passed; C++/QML formatting passed after formatting LibraryWorkspaceBar.qml. No production packaging or physical-device acceptance was performed.

## Read next

- [README.md](README.md)
- [docs/architecture.md](docs/architecture.md)
- [docs/features/spoken-scripture.md](docs/features/spoken-scripture.md)
- [docs/features/workspaces.md](docs/features/workspaces.md)
- [docs/testing.md](docs/testing.md)
- [docs/launch-checklist-v1.md](docs/launch-checklist-v1.md)
- [docs/storage.md](docs/storage.md)

## Next steps

Test real Telugu/English speech and mixer feeds under media/output load; test permissions, silence, disconnect/restart and Windows performance. Complete clean-machine packaging, signing/notarization, accessibility, rights and upgrade checks in the launch checklist.

## Data outside Git

User libraries, programs, app databases and optional downloaded models live in application-support locations rather than Git. The 575 MB Whisper model can be downloaded again; user-created content needs its own backup.

## Resume prompt

> Read PROJECT_CONTEXT.md, README.md and the linked status/architecture documents. Inspect git status and the current branch. Use the private recovery pack's matching chat transcripts for earlier user decisions. Report what is preserved and what remains unverified before continuing the next requested change. Preserve existing user data and distinguish local development from production.
