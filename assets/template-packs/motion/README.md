# Selah motion backgrounds

Twelve original, silent 1920 × 1080 H.264 MP4 loops, 20 seconds at 24 fps. These are reusable
background cues, independent of slide templates and text. Each family has three coordinated
levels that progressively add light, definition, movement or surface detail.

| Family | 01 Gentle | 02 Flowing | 03 Full |
| --- | --- | --- | --- |
| Crosslight | Soft cross silhouette and slow atmospheric haze | Defined amber rim, drifting haze and light rays | Sharper cross, stronger rays and more active haze |
| Heavenward | Sparse blue cloud vault and a soft opening | Fuller clouds, faster circulation and warmer light | Dense rolling cloud rings and brighter shafts |
| Gathering Storm | Dark, slow cloud banks | More active clouds with internal illumination | Stronger cloud movement and slowly illuminated filaments |
| Stone & Light | Restrained stone cross, small rotation and low lighting | Wider motion and more surface illumination | Wider light sweep, revealed facets and stronger haze |

**Present → Backgrounds:** search the family name, then select `01 Gentle`, `02 Flowing` or
`03 Full` as the song builds. The background runs independently of lyric and Scripture cues.
Search `Gentle`, `Flowing` or `Full` to compare the same intensity across families. The same
videos are in **Libraries → Media** for reuse in designs. Each video has no audio track.

Use Gentle for prayer and long readings, Flowing for verses, and Full for choruses and closing
moments. The original artwork intentionally limits brightness for warm-white text (`#F8F5EF`).
The automated authoring check samples decoded video frames for 4.5:1 contrast and examines the
loop boundary and visible movement. This is a source-image check, not a projector measurement.

The artwork is embedded in Qt resources. Startup creates durable, hash-named local copies and
repairs missing or damaged copies without overwriting edited templates or service snapshots.
The media-only manifest adds background cues and creates no presentation decks or templates.

## Provenance and regeneration

All geometry, noise fields, cloud animation and lighting were authored for Selah. No downloaded
artwork, footage, extracted textures, fonts or audio are included. `sources.json` records the
four reference pages and the visual ideas reviewed; the references are not source assets.

The files in `media/` and original authoring sources in `scripts/worship-motion/` are dedicated
to the public domain under [CC0 1.0 Universal](https://creativecommons.org/publicdomain/zero/1.0/).
They may be modified and redistributed with the app without attribution.

On a Mac with Swift, Metal and FFmpeg, regenerate with:

```sh
python3 scripts/worship-motion/render.py
python3 scripts/worship-motion/check.py
```

Use `--preview` to render the three levels as stills, or `--family crosslight` to regenerate one
family. The renderer depends only on deterministic frame time. Every animated term completes
an integer number of cycles per loop; it has no random frame-time state. Metal and FFmpeg are
only authoring tools. Playback uses the app's existing Qt Multimedia system on supported platforms.
