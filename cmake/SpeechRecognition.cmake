# Local speech recognition is compiled into the app on every desktop platform.
# A multilingual model is downloaded separately, only at the operator's request.
include(FetchContent)
set(BUILD_SHARED_LIBS OFF)
set(WHISPER_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(WHISPER_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(WHISPER_BUILD_SERVER OFF CACHE BOOL "" FORCE)
set(WHISPER_CURL OFF CACHE BOOL "" FORCE)
set(GGML_NATIVE OFF CACHE BOOL "Distributable binaries must not target the build host" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "Do not require an external OpenMP runtime" FORCE)
set(GGML_METAL_EMBED_LIBRARY ON CACHE BOOL "Keep the macOS shader in the executable" FORCE)
FetchContent_Declare(selah_whisper
    URL https://codeload.github.com/ggml-org/whisper.cpp/tar.gz/96ec4d9823e9d0211944172da35f9f29134af990
    URL_HASH SHA256=4d46e659151f31535b3947e322a58b0c604d3cbe93dfb284294e989a19d25ad7
    DOWNLOAD_EXTRACT_TIMESTAMP TRUE)
FetchContent_MakeAvailable(selah_whisper)
# The runtime is linked into Selah. Do not package dependency SDK headers/archives.
set_property(DIRECTORY "${selah_whisper_SOURCE_DIR}" PROPERTY EXCLUDE_FROM_ALL TRUE)
install(FILES "${selah_whisper_SOURCE_DIR}/LICENSE" DESTINATION share/selah/licenses
    RENAME whisper.cpp-MIT.txt)
