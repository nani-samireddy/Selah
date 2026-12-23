# Listen for Scripture

The top toolbar's Listen button starts listening; the same button stops it.
The settings icon beside it opens a dropdown for microphone or mixer input and
an optional spoken language (automatic detection, Telugu, or English). Microphone
and language choices are remembered, and can be changed while stopped. The primary
and optional second Bible follow Scripture mode; there is no separate listener
Bible setting. If needed, download the separate 575 MB multilingual speech model
from this dropdown, then use Listen. It stays local and works offline after setup. Luma's Needle
model is a separate text-search model and cannot transcribe speech.

Suggestions appear above the Present workspace. Preview opens a private preview;
Present adds the exact saved verse to the live deck using the current output
mode. It does not enable an audience display that was off. Recognition and
preview never change output. Ambiguous number order requires preview and a
second, explicit Present action.

Chapter, verse and book can occur in any order when their roles are spoken:
“verse sixteen, chapter three, John,” “John, third chapter, sixteenth verse,” or
“యోహాను మూడవ అధ్యాయం పదహారవ వచనం.” Short fragments are joined for up to 12 seconds.
An unlabelled “sixteen three John” offers both interpretations that exist in the
chosen Bible. The listener does not infer scripture from verse quotations,
resolve “the next verse,” or follow an unspoken book/chapter context yet. The
initial parser handles one verse per reference; ranges need explicit manual
selection in Scripture mode. Music, accented speech, room noise and mixed
languages need real-service acceptance tests; recognition can be wrong.

The Listen button changes to Stop listening while capture is active; click the
same button to stop. This toolbar control remains visible across workspaces.
Closing the settings dropdown does not stop capture.
Quitting, an input disconnect, capture error, or
permission denial stops it; it never starts after a restart or session recovery.
Audio is held only in an eight-second memory buffer, never written or uploaded.
The last transcript and up to five suggestions are held in memory only. Stop
clears audio and transcript context; Clear removes suggestions and private preview.

The model loads on a worker before capture starts, then remains resident. A
single worker decodes rolling windows up to six seconds, after a short pause or
roughly every 2.5 seconds during continuous speech. The UI never waits for
inference, silence does not enqueue work, and a busy recognizer takes the newest
bounded window rather than creating an increasing backlog. This is short-window
recognition, not word-by-word streaming. A status warns when decoding exceeds
2.5 seconds. Hardware and audio determine actual end-to-end latency; do not
advertise instant recognition or launch-ready Telugu accuracy without evidence.

The initial Windows x64 speech runtime requires AVX2 and Windows 10 version 2004
or later. Start fails with an explanation on unsupported hardware/OS; the rest of
Selah remains usable. macOS uses Metal when available. The Windows capability
guard uses [Microsoft's processor-feature API](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-isprocessorfeaturepresent).

## Verification

`python3 scripts/build.py --jobs 2 --target church-deck-tests`

`QT_QPA_PLATFORM=offscreen build/tests/church-deck-tests --speech` checks reference
orders, Telugu and mixed transcripts, fragmented speech, ambiguous numbers,
invalid references, deduplication, output safety, audio resampling and bounds.

Optional real-model test (mono 16 kHz signed-16 WAV saying John 3:16 in any order):
`build/tests/church-deck-tests --speech-audio /path/to/model.bin /path/to/reference.wav`

Before launch, verify real Telugu/English and mixed speech with a direct mixer
feed on both macOS and Windows, measure time from the final spoken reference
component to the suggestion, and rehearse output/video load, silence/music,
permission denial, device disconnect/reconnect, start/stop and app restart.

Development verification, 10 December 2026: the updated buffer checks cover a
short utterance after long silence, rejected 20 ms fragments, trimming, gain and
bounded memory. Synthetic Telugu audio saying “కీర్తనలు మూడు ఆరు,” including a
leading idle period, matched PSA 3:6 using the real local model in 1,487 ms of
recognition time on this Mac (excluding model startup and input buffering).
Automatic language selection compares Telugu and English instead of choosing a
neighbouring language for a three-word reference. If that first decoding produces
no complete reference, it tries the other supported language and uses that text
only if a reference is recovered. End-of-segment decoding avoids repeated phrase
endings; an English sample saying “verse sixteen, chapter three, John” matched
JHN 3:16 in 948 ms in the phrase-ending test. Phonetic book/number matching
handles script and vowel variations; uncertain book matches require review.
The last recognized text and missing-reference/no-speech states are now visible.
Real human speech, physical mixer feeds and Windows performance still require
acceptance testing; this synthetic sample is not a guarantee of recognition accuracy.
