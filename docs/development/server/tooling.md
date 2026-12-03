# Repository tools

- `server/tools/SrdPack` regenerates the SRD base pack (`cd server && dotnet run --project tools/SrdPack`). It writes
  the dataset heading lines (`# ...`) as bold paragraphs (`SrdText`), since packs reject headings.
  `SrdClassColors` computes each class `color` from its OKLCH hue at L 0.72 and C 0.10 (chroma lowered
  in 5 % steps until the colour fits sRGB), so the 12 classes share lightness and chroma.
- `server/tools/PackValidator` builds `opentrpg-pack-validate`: `<pack.json> [--requires <pack.json>...]`
  validates without a database (exit 0 valid, 1 errors, 2 usage or file), `--schema [<out.json>]` writes the
  JSON Schema. The release publishes it self-contained for linux-x64 and win-x64 with the schema; the
  `PackValidatorCommandTests` and `StandalonePackValidatorTests` cover it (the latter fails when
  `docs/content-pack.schema.json` is stale).

- `tool/rasterize_launcher_icons.js` turns `app/assets/brand/launcher/*.svg` into the Android
  launcher PNGs. Run from the repo root: `node tool/rasterize_launcher_icons.js "$PWD"`. Needs
  Playwright with Chromium. The SVG is inlined in the page, because loading it as a file shows the
  browser's broken image glyph. `app/test/launcher_icon_test.dart` checks the result.
