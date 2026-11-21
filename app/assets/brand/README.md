# Marca de OpenTRPG

Dibujada a mano para el proyecto (licencia del proyecto). Ninguna imagen es generada por IA ni
procede de terceros.

- `opentrpg-mark.svg`: el símbolo, un d20 de resina "Nebulosa" con una "T" grabada en oro en la
  cara superior. Se usa en la app (`BrandMark`, `BrandLockup` en
  `packages/core/lib/core/theme/brand.dart`).
- Logotipo: no es una imagen. `BrandLockup` lo compone con texto: "Open" en Atkinson Hyperlegible
  Next y "TRPG" en Cinzel, con "rol de mesa" encima de "TRPG" como anotación *ruby*, a la manera
  en que la tipografía japonesa glosa un término (TRPG es el nombre japonés del rol de mesa): en
  minúsculas, sin espaciado añadido, centrada sobre "TRPG" y nunca más ancha que esa palabra (se
  reduce si haría falta).
- `launcher/`: fuentes de las capas del icono de Android (viewBox de 108 dp: zona segura de
  66 dp centrada).
  - `foreground.svg`, `background.svg` y `monochrome.svg` son las capas del icono adaptativo
    (`mipmap-anydpi-v26/ic_launcher.xml`).
  - `legacy.svg` es el icono heredado.

## Regenerar los PNG de Android

Rasteriza cada SVG con cualquier renderizador que soporte degradados radiales (por ejemplo
Chromium o Inkscape) a estos tamaños, sin fondo salvo en `background` y `legacy`:

| Densidad | Capas adaptativas (108 dp) | `ic_launcher.png` (48 dp, esquinas al 22 %) |
|---|---|---|
| mdpi | 108 px | 48 px |
| hdpi | 162 px | 72 px |
| xhdpi | 216 px | 96 px |
| xxhdpi | 324 px | 144 px |
| xxxhdpi | 432 px | 192 px |

Destino: `app/android/app/src/main/res/mipmap-<densidad>/ic_launcher_{foreground,background,monochrome}.png`
e `ic_launcher.png`.

Colores: los del set Nebulosa (`AppTokens.dark`): noche `#0F0A1C`, resina `#B77CFF`, remolino
`#6CB8FF` y purpurina `#F3C55A`.
