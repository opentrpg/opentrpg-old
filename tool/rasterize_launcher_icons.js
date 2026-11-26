// Rasterizes app/assets/brand/launcher/*.svg into the Android launcher PNGs.
// The SVG goes inline in the page (loading it as a file shows the browser's
// "broken image" glyph instead). Run from the repo root:
//   node tool/rasterize_launcher_icons.js "$PWD"
// Needs Playwright with Chromium. app/test/launcher_icon_test.dart checks the result.
const { chromium } = require('playwright');
const fs = require('fs');
const repo = process.argv[2];
const src = repo + '/app/assets/brand/launcher/';
const res = repo + '/app/android/app/src/main/res/';
const dens = { mdpi: 1, hdpi: 1.5, xhdpi: 2, xxhdpi: 3, xxxhdpi: 4 };
(async () => {
  const browser = await chromium.launch();
  const page = await browser.newPage();
  async function shot(svgFile, px, out, rounded) {
    const svg = fs.readFileSync(src + svgFile, 'utf8');
    const radius = rounded ? `border-radius:${px * 0.22}px;overflow:hidden;` : '';
    await page.setViewportSize({ width: px, height: px });
    await page.setContent(`<html><body style="margin:0;background:transparent">
      <div style="width:${px}px;height:${px}px;${radius}">${svg.replace('<svg ', `<svg width="${px}" height="${px}" `)}</div></body></html>`);
    await page.screenshot({ path: out, omitBackground: true, clip: { x: 0, y: 0, width: px, height: px } });
  }
  for (const [d, k] of Object.entries(dens)) {
    const dir = res + 'mipmap-' + d + '/';
    for (const layer of ['foreground', 'background', 'monochrome'])
      await shot(layer + '.svg', Math.round(108 * k), dir + 'ic_launcher_' + layer + '.png', false);
    await shot('legacy.svg', Math.round(48 * k), dir + 'ic_launcher.png', true);
  }
  await browser.close();
})();
