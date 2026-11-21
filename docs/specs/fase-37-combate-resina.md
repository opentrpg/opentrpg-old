# Fase 37 — Pantalla de combate en la identidad "dados de resina"

Contrato de la fase. Viene de la crítica de diseño (`.impeccable/critique/`) y del contrato de
dirección de la superficie (`.impeccable/surfaces/characters-ui-combat-vitals-section-dart-*.md`):
léelo, porque manda sobre cualquier gusto propio. El tema ya está hecho (`core/theme`: sets de
resina, `ResinSurface`/`ResinPainter`, tarjetas tonales, Cinzel + Atkinson). Esta fase lleva la
pantalla de combate y lo que la rodea a ese mundo.

Regla general: **un único botón relleno (`FilledButton`) por tarjeta o grupo**; las demás acciones
son tonales (`FilledButton.tonal`) o con borde. Solo colores de `context.tokens` y del
`ColorScheme`. Textos en español con tuteo neutro. Objetivos táctiles de 48 dp. Con la letra del
sistema al 130 % (`TextScaler.linear(1.3)`) en un teléfono de 400 dp de ancho no se trunca
ninguna etiqueta de la banda de vida ni de las pestañas.

## 1. Banda de vida (`dnd5e/lib/characters/ui/combat/vitals_section.dart`)

- PG: "20 / 28" grande, en cifras tabulares, y los temporales **en la misma línea** como "+3 temp"
  (al tocarlos se editan, como hoy). Desaparece el chip truncado "PG temporale…".
- Barra de PG a todo el ancho, rellena con `ResinSurface` (la fracción de PG es el ancho del
  relleno). Con un 25 % o menos de PG, la cifra usa `bloodText`.
- Fila de cambio de PG con **etiquetas**: `[− Daño] [cantidad] [+ Curar]`. Daño es un botón
  tonal en el tono `blood` y Curar en `moss` (`ColorScheme`/tokens, sin hex). La cantidad lleva
  la etiqueta accesible "Cantidad". Se mantiene la semántica actual (daño a temporales primero,
  etc.).
- Estados: "Sin estados" con una acción etiquetada "+ Estado".

## 2. Navegación interna del combate

- Las secciones Acciones · Conjuros · Recursos · Estado usan un control estándar (`TabBar` o
  `SegmentedButton`) del tema: selección en `ember`, nunca en dorado. Cuando no caben, se
  desplazan sin cortar texto.

## 3. Tarjetas de acción, ataque y rasgo

- Título de la tarjeta en la fuente de texto (Atkinson, peso 700). Cinzel queda para el nombre del
  personaje y las cabeceras de sección.
- Ataque: "Tirar ataque" relleno; "Tirar daño" tonal; variantes ("Dos manos", "Crítico") con
  borde.
- Rasgos con uso ("1d10 + 3 PG", "Usar"): tonales.
- Contenido real denso (paquetes con 55–65 rasgos por clase): las tarjetas no crecen por
  ornamento. Sin bordes dorados ni tarjetas anidadas nuevas.

## 4. Cabecera del personaje

- El subtítulo de la barra superior usa **el mismo nombre de clase que la sección de combate**
  (hoy pone "Fighter 3" arriba y "Guerrero (nivel 3)" abajo). Busca de dónde sale el nombre
  traducido y reutilízalo; la raza se queda como venga del contenido si no hay traducción.
- En la pestaña Detalle no se repite el nombre que ya está en la barra superior; se mantienen el
  retrato, el estado y "Editar hoja".
- El retrato lleva un aro fino de resina (`ResinSurface` con forma circular) alrededor.

## 5. Dados

- El botón flotante de dados de la hoja es un **dado de resina**: `ResinSurface` con forma
  redondeada (16), el icono `AppIcons.d20` en `bone` y sin el anillo negro actual.
- En la hoja de resultado de tirada (`core/features/dice/ui/dice_sheet.dart`), un **20 natural**
  dispara una sola vez un destello de purpurina (`oldGold`), de menos de 600 ms; con movimiento
  reducido no se anima (aparece estático).
- Pantalla Dados: los dados (d4…d100) son botones tonales; "Tirar" es el único relleno.

## 6. Mesa del DM

- Los botones de acción de grupo (descansos, conceder nivel, mensaje secreto, dados) son tonales;
  ninguno relleno.

## Pruebas (`app/test`)

- Actualiza las que fijaban el aspecto anterior sin perder lo que verificaban.
- Nuevas: Daño y Curar etiquetados y funcionales; temporales en la línea de PG; el subtítulo usa el
  nombre de clase de la sección de combate; un solo `FilledButton` en la tarjeta de ataque; el
  destello del 20 natural aparece y no se anima con movimiento reducido; a 1.3× en 400 dp no hay
  desbordes en la banda de vida (sin excepciones de overflow).
- `flutter analyze` sin errores ni avisos nuevos (los `deprecated_member_use` de la versión de
  Flutter no cuentan) y `flutter test` en verde, salvo `sessions_test.dart` "la vista mensual
  marca los días…", que ya fallaba antes por depender de la fecha.

## 7. Descripciones largas

Medido en paquetes de contenido reales (no versionados):
- dotes: mediana de unos 580 caracteres, el 90 % por debajo de 1.250 y un máximo de unos 3.000;
- rasgos de clase: mediana de 365 y máximo de más de 8.000;
- hechizos: mediana de casi 500;
- opciones de clase: mediana de 234 y máximo de 1.400.

Las pantallas se diseñan para esas cifras, no para el SRD.

- En tarjetas y listas (rasgos, recursos, ataques, conjuros, dotes), la descripción se recorta a
  3 líneas como máximo, con "Ver más" (48 dp) para el texto completo.
- El texto completo va en una hoja inferior desplazable, con una medida de lectura de 65–75
  caracteres, interlineado de 1,4–1,5 y texto seleccionable. Si ya existe una hoja de referencia,
  se reutiliza.
- Ninguna tarjeta crece sin límite por su descripción; botones y usos quedan siempre visibles.
- Test: un rasgo de 2.000 caracteres da una tarjeta de altura acotada, y "Ver más" muestra el
  texto completo. Los textos de prueba son ficticios.
