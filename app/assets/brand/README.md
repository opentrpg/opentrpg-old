# OpenTRPG brand

Drawn by hand for the project (under the project licence). No image comes from a third party.

- `opentrpg-mark.svg`: the symbol, a "Nebula" resin d20 with a "T" engraved in gold on the top face.
  It is used in the app (`BrandMark`, `BrandLockup` in `packages/core/lib/core/theme/brand.dart`).
- Logotype: it is not an image. `BrandLockup` composes it with text: "Open" in Atkinson Hyperlegible
  Next and "TRPG" in Cinzel, with "tabletop RPG" above "TRPG" as a *ruby* annotation, the way Japanese
  typography glosses a term (TRPG is the Japanese name for tabletop RPG): in lowercase, with no added
  spacing, centred over "TRPG" and never wider than that word (it shrinks if needed).
- `launcher/`: sources of the Android icon layers (108 dp viewBox: 66 dp safe zone, centred).
  - `foreground.svg`, `background.svg` and `monochrome.svg` are the layers of the adaptive icon
    (`mipmap-anydpi-v26/ic_launcher.xml`).
  - `legacy.svg` is the legacy icon.

## Regenerating the Android PNGs

From the repository root, with Playwright and Chromium:

```bash
node tool/rasterize_launcher_icons.js "$PWD"
```

The script inlines each SVG in the page: loading it as a file leaves the browser's "broken image"
glyph, which on the phone shows up as a black icon. `app/test/launcher_icon_test.dart` checks that
each layer has the die. The sizes, with no background except in `background` and `legacy`:

| Density | Adaptive layers (108 dp) | `ic_launcher.png` (48 dp, 22 % corners) |
|---|---|---|
| mdpi | 108 px | 48 px |
| hdpi | 162 px | 72 px |
| xhdpi | 216 px | 96 px |
| xxhdpi | 324 px | 144 px |
| xxxhdpi | 432 px | 192 px |

Destination: `app/android/app/src/main/res/mipmap-<density>/ic_launcher_{foreground,background,monochrome}.png`
and `ic_launcher.png`.

Colours: those of the Nebula set (`AppTokens.dark`): night `#0F0A1C`, resin `#B77CFF`, swirl
`#6CB8FF` and glitter `#F3C55A`.
