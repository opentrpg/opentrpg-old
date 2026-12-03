import sys

sys.dont_write_bytecode = True

import hashlib
import json
import random
import subprocess
from pathlib import Path

from cues import CUES
from voices import RATE, finish, measure

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'app' / 'assets' / 'sounds'
MANIFEST = OUT / 'manifest.json'
HINT = 'run python3 tool/sounds/synth.py render'


def pcm(seed, peak_db, build):
    return finish(build(random.Random(seed)), peak_db)


def sha(data):
    return hashlib.sha256(data).hexdigest()


def ffmpeg(source, codec, output, data):
    command = [
        'ffmpeg', '-nostdin', '-hide_banner', '-loglevel', 'error', '-y', *source, '-i', 'pipe:0',
        '-map', '0:a', '-map_metadata', '-1', '-map_metadata:s:a', '-1',
        '-fflags', '+bitexact', '-flags:a', '+bitexact', *codec, '-f', 'ogg', output,
    ]
    return subprocess.run(command, input=data, stdout=subprocess.PIPE, check=True).stdout


def encode(data, target):
    raw = ['-f', 's16le', '-ar', str(RATE), '-ac', '1']
    opus = ['-c:a', 'libopus', '-b:a', '48k', '-application', 'audio', '-ar', str(RATE), '-ac', '1']
    stream = ffmpeg(raw, opus, 'pipe:1', data)
    ffmpeg(['-f', 'ogg'], ['-c', 'copy'], str(target), stream)


def decoded_peak(target):
    command = ['ffmpeg', '-nostdin', '-loglevel', 'error', '-i', str(target), '-f', 's16le', '-']
    raw = subprocess.run(command, stdout=subprocess.PIPE, check=True).stdout
    return measure(raw)['peakDbfs']


def render():
    OUT.mkdir(parents=True, exist_ok=True)
    manifest = {}
    for cue, seed, peak_db, build in CUES:
        data = pcm(seed, peak_db, build)
        target = OUT / (cue + '.opus')
        encode(data, target)
        entry = {'pcmSha256': sha(data), 'fileSha256': sha(target.read_bytes())}
        entry.update(measure(data))
        manifest[cue] = entry
        decoded = decoded_peak(target)
        if decoded > entry['peakDbfs'] + 1.0:
            print('%s: the encoded file peaks at %.2f dBFS; change the cue' % (cue, decoded))
            return 1
        print('%-10s %5d ms %6.2f dBFS' % (cue, entry['durationMs'], entry['peakDbfs']))
    MANIFEST.write_text(json.dumps(manifest, indent=2, sort_keys=True) + '\n')
    return 0


def check():
    problems = []
    try:
        manifest = json.loads(MANIFEST.read_text())
    except (OSError, ValueError):
        print('sounds: %s is missing or unreadable; %s' % (MANIFEST.relative_to(ROOT), HINT))
        return 1
    ids = {cue for cue, _, _, _ in CUES}
    files = {path.stem for path in OUT.glob('*.opus')}
    for cue in sorted(set(manifest) - ids):
        problems.append('%s: in the manifest but not defined in cues.py' % cue)
    for cue in sorted(files - ids):
        problems.append('%s: %s.opus has no cue in cues.py' % (cue, cue))
    for cue, seed, peak_db, build in CUES:
        entry = manifest.get(cue)
        target = OUT / (cue + '.opus')
        if entry is None:
            problems.append('%s: missing from the manifest' % cue)
            continue
        if not target.is_file():
            problems.append('%s: %s.opus is missing' % (cue, cue))
            continue
        data = pcm(seed, peak_db, build)
        expected = dict(measure(data), pcmSha256=sha(data))
        for key, value in expected.items():
            if entry.get(key) != value:
                problems.append('%s: generated %s differs from the manifest' % (cue, key))
        if entry.get('fileSha256') != sha(target.read_bytes()):
            problems.append('%s: %s.opus differs from fileSha256 in the manifest' % (cue, cue))
    if problems:
        print('sounds are out of date:')
        for problem in problems:
            print('  ' + problem)
        print(HINT)
        return 1
    return 0


def main(argv):
    actions = {'render': render, 'check': check}
    if len(argv) != 2 or argv[1] not in actions:
        print('usage: python3 tool/sounds/synth.py render|check')
        return 2
    return actions[argv[1]]()


if __name__ == '__main__':
    sys.exit(main(sys.argv))
