# Local speech recognition

Selah statically links whisper.cpp 1.9.6, revision
`96ec4d9823e9d0211944172da35f9f29134af990`, via the checksum-pinned source
archive in `cmake/SpeechRecognition.cmake`. Its MIT notice is in LICENSE.
No transcription service, Python installation, or external command is required.

The optional multilingual `ggml-large-v3-turbo-q5_0.bin` model is downloaded from
ggerganov/whisper.cpp on Hugging Face, revision
`5359861c739e955e79d9a303bcbc70fb988958b1`, and verified against SHA-256
`394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2`.
Model weights derive from OpenAI Whisper (MIT).

Upstream: https://github.com/ggml-org/whisper.cpp
Weights: https://huggingface.co/ggerganov/whisper.cpp
Original model: https://github.com/openai/whisper
