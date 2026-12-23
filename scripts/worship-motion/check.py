#!/usr/bin/env python3
"""Validate bundled worship videos: offline format, visible motion, contrast and loop seam."""
import json
from pathlib import Path
import subprocess

ROOT = Path(__file__).resolve().parents[2]
PACK = ROOT / 'assets/template-packs/motion'
WIDTH, HEIGHT = 160, 90
FRAME_BYTES = WIDTH * HEIGHT * 3

def run(command):
    return subprocess.check_output(command)

def decode(path, filters):
    return run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-threads', '2', '-i', str(path),
                '-vf', filters + f',scale={WIDTH}:{HEIGHT}', '-pix_fmt', 'rgb24',
                '-fps_mode', 'passthrough', '-f', 'rawvideo', 'pipe:1'])

def difference(a, b):
    return sum(abs(x-y) for x, y in zip(a, b)) / len(a)

def main():
    manifest = json.loads((PACK / 'templates.json').read_text())
    assert not manifest['templates'], 'Motion backgrounds must not create templates/decks'
    assert len(manifest['media']) == 12, 'Expected four families with three levels'
    linear = [(v/255)/12.92 if v/255 <= .04045 else ((v/255+.055)/1.055)**2.4 for v in range(256)]
    foreground = sum(c * linear[v] for c, v in zip((.2126, .7152, .0722), (248, 245, 239)))
    report = []
    for entry in manifest['media']:
        path = PACK / 'media' / entry['file']
        info = json.loads(run(['ffprobe', '-v', 'error', '-show_streams', '-show_format', '-of', 'json', str(path)]))
        videos = [s for s in info['streams'] if s['codec_type'] == 'video']
        assert len(videos) == 1 and all(s['codec_type'] != 'audio' for s in info['streams']), path
        stream = videos[0]
        assert (stream['codec_name'], stream['pix_fmt'], stream['width'], stream['height'], stream['avg_frame_rate'], int(stream['nb_frames'])) == ('h264', 'yuv420p', 1920, 1080, '24/1', 480), path
        assert abs(float(info['format']['duration'])-20) < .01, path
        pixels = decode(path, 'fps=1')
        frames = [pixels[i:i+FRAME_BYTES] for i in range(0, len(pixels), FRAME_BYTES)]
        assert len(frames) == 20, path
        brightest = max(.2126*linear[r]+.7152*linear[g]+.0722*linear[b]
                        for r,g,b in zip(pixels[0::3],pixels[1::3],pixels[2::3]))
        contrast = (foreground+.05)/(brightest+.05)
        motion = sum(difference(a,b) for a,b in zip(frames,frames[1:]))/(len(frames)-1)
        assert contrast >= 4.5, f'{path}: contrast {contrast:.2f}:1'
        assert motion > .05, f'{path}: no visible decoded movement'
        boundary = decode(path, r'select=eq(n\,0)+eq(n\,479)')
        assert len(boundary) == 2*FRAME_BYTES, path
        seam = difference(boundary[:FRAME_BYTES], boundary[FRAME_BYTES:])
        assert seam <= max(1.5, motion*.4), f'{path}: visible seam {seam:.3f}'
        report.append(dict(name=entry['name'],file=entry['file'],family=entry['family'],intensity=entry['intensity'],
                           contrast=round(contrast,3),motion=round(motion,3),seam=round(seam,3),
                           meanBrightness=round(sum(pixels)/len(pixels),3),bytes=path.stat().st_size))
        print(f"{entry['name']}: contrast {contrast:.2f}:1, movement {motion:.3f}, seam {seam:.3f}", flush=True)
    for family in {r['family'] for r in report}:
        levels = sorted((r for r in report if r['family']==family), key=lambda r:r['intensity'])
        assert [r['intensity'] for r in levels] == [1,2,3]
        assert levels[2]['meanBrightness'] > levels[0]['meanBrightness']*1.12, f'{family}: Full should add visual energy'
        assert levels[2]['motion'] > levels[0]['motion']*1.1, f'{family}: Full should have stronger movement'
    output = ROOT / 'captures/motion-backgrounds/validation.json'
    output.parent.mkdir(parents=True,exist_ok=True)
    output.write_text(json.dumps(report,ensure_ascii=False,indent=2)+'\n')
    print('Passed: twelve offline loops, increasing intensity, readable text, visible motion and matched seams.')
    return 0

if __name__ == '__main__':
    raise SystemExit(main())
