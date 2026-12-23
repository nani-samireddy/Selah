# Synthetic speech regression samples

These are generated test utterances, not recordings of a person or a service.
They contain Bible book names and numbers only. Created locally with macOS `say`,
then converted with FFmpeg to mono 16 kHz signed-16 PCM WAV:

- `psalms-te.wav`: Geeta (`te_IN`), “కీర్తనలు మూడు ఆరు” (Psalms 3:6), 175 wpm.
- `john-en.wav`: Samantha, “Verse sixteen, chapter three, John” (John 3:16), 190 wpm.

Run the actual recognizer with a verified multilingual model:

```
build/tests/church-deck-tests --speech-audio /path/to/model.bin tests/fixtures/speech/psalms-te.wav auto 'PSA 3:6'
build/tests/church-deck-tests --speech-audio /path/to/model.bin tests/fixtures/speech/john-en.wav auto 'JHN 3:16'
```

The tests read the WAV through the same resampling, voice buffering, recognizer
and reference matcher. The model is not downloaded or speech played automatically.
Use real speakers and mixer feeds for acceptance; synthetic speech does not
establish accent, noise or Windows performance coverage.
