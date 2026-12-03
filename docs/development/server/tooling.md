# Repository tools

- `tool/rasterize_launcher_icons.js` turns `app/assets/brand/launcher/*.svg` into the Android
  launcher PNGs. Run from the repo root: `node tool/rasterize_launcher_icons.js "$PWD"`. Needs
  Playwright with Chromium. The SVG is inlined in the page, because loading it as a file shows the
  browser's broken image glyph. `app/test/launcher_icon_test.dart` checks the result.
