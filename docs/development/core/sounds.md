# Sounds

## Cues
- Sixteen built-in cues live in `app/assets/sounds/<id>.opus` (declared as `assets/sounds/` in
  both host pubspecs): `level-up`, `rest`, `message`, `request`, `approved`, `rejected`, `turn`,
  `shop`, `activation`, `dice`, and the game cues `spend`, `recover`, `damage`, `heal`, `down`,
  `concentration`. The player loads a cue by id, which is the file stem.
- Mono, 48 kHz, Ogg Opus at 48 kbps; each lasts under 2 s and peaks at -6.5 dBFS or lower
  (`rest` at -10), with soft attacks and releases. The game cues are shorter (`spend` 0.125 s,
  the rest under 0.8 s) and quieter, peaking between -10.5 and -14 dBFS. When each one plays is in DESIGN.md, "Sound".
- They are synthesized from code, never recorded or downloaded; the licence note is
  `app/assets/licenses/SOUNDS.txt`.

## Generator
- `tool/sounds/` is Python 3 with the standard library only. `voices.py` holds the building
  blocks (additive tones with per-partial decay, FM, exponential glides, filtered noise, a
  resonant ping, envelopes, normalization to 16-bit PCM); `cues.py` defines each cue as a function
  of a `random.Random` with a fixed seed and its target peak, and appends the game cues from
  `game.py`; `synth.py` is the command line.
- The PCM is the same on every machine: plain float math rounded to little-endian int16.
- `python3 tool/sounds/synth.py render` renders every cue and encodes it with ffmpeg (`libopus`,
  `-application audio`, bit-exact flags, no metadata). It encodes and then remuxes with a stream
  copy, so the files carry only the Opus header and the vendor string `ffmpeg`, no comments. It
  decodes each file again and stops if the codec raised the peak by more than 1 dB (a lone pure
  sine sweep did; a little filtered noise fixed it).
- `app/assets/sounds/manifest.json` records per cue `pcmSha256`, `fileSha256`, `durationMs` and
  `peakDbfs`. Rendering twice gives the same bytes.
- `python3 tool/sounds/synth.py check` needs no ffmpeg: it renders the PCM again and compares it
  and the committed files with the manifest, and fails on a cue without a file or a file without
  a cue. `scripts/check-rules.sh` runs it; the rules script also applies the length and comment
  rules to the Python files.

## Adding or changing a cue
1. Write the function in `cues.py` (or `game.py` for a game cue) and add
   `(id, seed, peak, function)` to `CUES` (or `GAME`).
2. Run `render`, listen on a phone speaker and on a laptop, and commit the `.opus` files with the
   manifest.
3. Add the value to `AlertCue`, the id to `soundCues` in `app/test/sound_assets_test.dart` and
   to the fixed id list in `app/test/alerts/alert_settings_test.dart`, and the moment it plays
   to DESIGN.md.
4. A new ffmpeg or libopus may encode different bytes: `check` then fails on `fileSha256` only;
   render again and commit the result.
