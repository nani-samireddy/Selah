#!/usr/bin/env python3
"""Regenerate original, seamless worship loops. macOS Metal + Swift + FFmpeg are authoring-only.

No downloaded artwork or runtime dependencies are used. Run from any directory:
  python3 scripts/worship-motion/render.py
Use --preview to render the three intensity posters without encoding full videos.
"""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
SOURCE = Path(__file__).resolve().parent
PACK = ROOT / 'assets/template-packs/motion'
FAMILIES = [('crosslight', 'Crosslight'), ('heavenward', 'Heavenward'),
            ('gathering-storm', 'Gathering Storm'), ('stone-light', 'Stone & Light')]
LEVELS = ['Gentle', 'Flowing', 'Full']
FPS = 24
DURATION = 20

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--preview', action='store_true')
    parser.add_argument('--family', choices=[f[0] for f in FAMILIES])
    parser.add_argument('--output', type=Path, default=ROOT / 'captures/motion-backgrounds')
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    (PACK / 'media').mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='selah-motion-') as temporary:
        renderer = str(Path(temporary) / 'render')
        subprocess.run(['xcrun', 'swiftc', '-O', str(SOURCE / 'render.swift'), '-o', renderer], check=True)
        entries = []
        for family, (slug, name) in enumerate(FAMILIES):
            for level, label in enumerate(LEVELS, 1):
                stem = f'{slug}-{level:02}-{label.lower()}'
                entries.append(dict(file=stem + '.mp4', name=f'{name} · {level:02} {label}',
                                    kind='video', family=slug, intensity=level))
                if args.family and args.family != slug:
                    continue
                width, height = (960, 540) if args.preview else (1920, 1080)
                count = 1 if args.preview else FPS * DURATION
                output = args.output / (stem + '.png') if args.preview else PACK / 'media' / (stem + '.mp4')
                command = [renderer, str(SOURCE / 'scene.metal'), str(family), str(level),
                           str(width), str(height), str(DURATION), str(FPS), '0', str(count)]
                encode = ['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-f', 'rawvideo',
                          '-pixel_format', 'rgba', '-video_size', f'{width}x{height}',
                          '-framerate', str(FPS), '-i', 'pipe:0', '-an']
                if args.preview:
                    encode += ['-frames:v', '1']
                else:
                    encode += ['-c:v', 'libx264', '-preset', 'fast', '-crf', '21',
                               '-pix_fmt', 'yuv420p', '-movflags', '+faststart', '-threads', '2',
                               '-color_primaries', 'bt709', '-color_trc', 'bt709', '-colorspace', 'bt709']
                print(f'Rendering {name} / {label} → {output.name}', flush=True)
                with subprocess.Popen(command, stdout=subprocess.PIPE) as render:
                    result = subprocess.run([*encode, str(output)], stdin=render.stdout)
                    render.stdout.close()
                    if render.wait() != 0 or result.returncode != 0:
                        raise RuntimeError(f'Render failed: {stem}')
                if not args.preview:
                    subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-i',
                                    str(output), '-frames:v', '1', '-vf', 'scale=960:540',
                                    str(args.output / (stem + '.png'))], check=True)
        if not args.preview:
            manifest = dict(pack='motion', version=1, templates=[], media=entries,
                            duration=DURATION, fps=FPS, width=1920, height=1080,
                            description='Original silent loops, grouped by family and increasing intensity')
            (PACK / 'templates.json').write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + '\n')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
