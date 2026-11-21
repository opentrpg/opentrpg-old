---
name: OpenTRPG
description: Companion de rol de mesa presencial con la identidad "dados de resina" sobre una noche violeta.
colors:
  ember: "#B77CFF"
  old-gold: "#F3C55A"
  arcane: "#6CB8FF"
  moss: "#4ED39A"
  blood: "#FF5C86"
  obsidian: "#0F0A1C"
  stone: "#1A1330"
  stone-raised: "#241B40"
  bone: "#F2ECFF"
  bone-muted: "#B6AAD6"
  rune: "#3B2E63"
  on-ember: "#000000"
  ember-light: "#6A2FC4"
  old-gold-light: "#8A5F00"
  arcane-light: "#1F5FA8"
  moss-light: "#1E7A52"
  blood-light: "#B0234B"
  obsidian-light: "#F3EEFC"
  stone-light: "#E8E0F8"
  stone-raised-light: "#EEE8FA"
  bone-light: "#1A1030"
  bone-muted-light: "#4E4470"
  rune-light: "#B6A8DA"
  on-ember-light: "#FFFFFF"
typography:
  display:
    fontFamily: "Cinzel, serif"
    fontSize: "36px"
    fontWeight: 400
    lineHeight: 1.22
  headline:
    fontFamily: "Cinzel, serif"
    fontSize: "28px"
    fontWeight: 700
    lineHeight: 1.29
  title:
    fontFamily: "Cinzel, serif"
    fontSize: "22px"
    fontWeight: 700
    lineHeight: 1.27
  title-section:
    fontFamily: "Cinzel, serif"
    fontSize: "16px"
    fontWeight: 700
    lineHeight: 1.5
  hp-figure:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "28px"
    fontWeight: 600
    lineHeight: 1.1
    fontFeature: "tnum"
  numeric:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.5
    fontFeature: "tnum"
  body:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.5
  body-small:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "12px"
    fontWeight: 400
    lineHeight: 1.33
  label:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "14px"
    fontWeight: 600
    lineHeight: 1.43
  tab:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "15px"
    fontWeight: 700
  nav-label:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "12px"
    fontWeight: 600
  badge:
    fontFamily: "Atkinson Hyperlegible Next, sans-serif"
    fontSize: "11px"
    fontWeight: 700
rounded:
  field: "4px"
  tab-indicator: "3px"
  hp-bar: "6px"
  chip: "8px"
  control: "10px"
  card: "12px"
  resin: "16px"
  dialog: "20px"
  full: "9999px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "16px"
  lg: "20px"
  touch: "48px"
  fab-clearance: "96px"
  list-pane: "420px"
components:
  button-filled:
    backgroundColor: "{colors.ember}"
    textColor: "{colors.on-ember}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal:
    backgroundColor: "#402C62"
    textColor: "{colors.bone}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal-damage:
    backgroundColor: "#512545"
    textColor: "#FE6A92"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-tonal-heal:
    backgroundColor: "#264149"
    textColor: "{colors.moss}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-outlined:
    backgroundColor: "transparent"
    textColor: "{colors.bone}"
    typography: "{typography.label}"
    rounded: "{rounded.control}"
    height: "48px"
  button-text:
    backgroundColor: "transparent"
    textColor: "{colors.ember}"
    typography: "{typography.label}"
    height: "48px"
  card:
    backgroundColor: "{colors.stone}"
    textColor: "{colors.bone}"
    rounded: "{rounded.card}"
    padding: "16px"
  app-bar:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    typography: "{typography.title}"
  tab:
    textColor: "{colors.bone}"
    typography: "{typography.tab}"
  chip:
    backgroundColor: "transparent"
    textColor: "{colors.bone}"
    typography: "{typography.label}"
    rounded: "{rounded.chip}"
  chip-action-type:
    textColor: "{colors.ember}"
    typography: "{typography.label}"
    rounded: "{rounded.card}"
  chip-requirement:
    backgroundColor: "transparent"
    textColor: "{colors.moss}"
    typography: "{typography.label}"
    rounded: "{rounded.chip}"
  badge:
    backgroundColor: "{colors.old-gold}"
    textColor: "#000000"
    typography: "{typography.badge}"
    rounded: "{rounded.full}"
  text-field:
    backgroundColor: "transparent"
    textColor: "{colors.bone}"
    typography: "{typography.body}"
    rounded: "{rounded.field}"
  navigation-bar:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    typography: "{typography.nav-label}"
  navigation-rail:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    typography: "{typography.nav-label}"
  map-island:
    backgroundColor: "{colors.stone-raised}"
    textColor: "{colors.bone}"
    rounded: "{rounded.card}"
  dialog:
    backgroundColor: "{colors.stone}"
    textColor: "{colors.bone}"
    rounded: "{rounded.dialog}"
  snack-bar:
    backgroundColor: "{colors.bone}"
    textColor: "{colors.obsidian}"
    rounded: "{rounded.control}"
  hp-bar:
    backgroundColor: "{colors.stone-raised}"
    rounded: "{rounded.hp-bar}"
    height: "12px"
  dice-fab:
    backgroundColor: "{colors.ember}"
    textColor: "{colors.bone}"
    rounded: "{rounded.resin}"
    size: "56px"
---

# Design System: OpenTRPG

## Overview

**Creative North Star: "El set de dados de resina sobre la mesa de noche"**

La app es la mesa de tu personaje con tu propio set de dados: un fondo de noche violeta casi negra, tarjetas en violeta tinta tonal y un color que **trabaja**. Cada acento tiene un oficio fijo: la resina principal es la acción, el rosa sangre de dragón es daño, el verde abismo es curación, el azul hielo es magia y la purpurina dorada marca lo que espera tu decisión o tu turno. El color se nota a gritos (es una app de rol, no de banco), pero nunca decora: si algo está teñido, significa algo.

La base es Material 3 de la plataforma. El mundo vive en cuatro capas: paleta, tipografía, densidad y un único gesto propio, **el relleno de resina** (remolino del set con destellos de purpurina), reservado para la barra de PG, el botón de dados, el aro del retrato y el logo. Todo lo demás son tokens planos. Es denso y operativo: se mira de reojo entre tiradas, con poca luz, así que el modo oscuro es el principal y lo numérico se lee de un vistazo.

Este mundo reemplazó a la identidad anterior ("obsidiana, brasa y pergamino", con bordes rúnicos dorados y trazo de pincel en todas las tarjetas). Los nombres de los roles (`obsidian`, `ember`, `oldGold`…) vienen de aquella identidad y se conservan en el código para que las preferencias guardadas sigan resolviendo; sus valores y significados son los de este documento. Rechazos confirmados: la piel de obsidiana y pergamino con borde rúnico en todo, y la hoja gris de app de banco con un acento tímido.

**Key Characteristics:**
- Noche violeta como suelo, tarjetas tonales con un filete fino en el color de línea del set, sin contorno dorado.
- Cinco acentos semánticos con significado estable en los seis sets.
- Resina con purpurina solo en cuatro lugares; el resto, plano.
- Cinzel para nombres y cabeceras; Atkinson Hyperlegible Next con cifras tabulares para todo lo que se opera.
- Contraste AA verificado por test en las doce variantes; objetivos de 48 dp; texto a 1.3x sin cortar lo crítico.
- El dorado solo dice "espera tu decisión" o "es tu turno", dentro de un `ReservedGold`.
- Una columna en el teléfono; rail desde 840 dp y lista con detalle desde 1200 dp, con el mismo diseño en el escritorio.

## Colors

Una noche violeta casi negra con acentos de dado de resina saturados y luminosos; en claro, una lavanda con los mismos acentos oscurecidos hasta leerse como texto. Los valores de la cabecera son el set por defecto, **Nebulosa**, en oscuro (sin sufijo) y en claro (sufijo `-light`). Los otros cinco sets rellenan los mismos roles (ver "Sets de resina").

### Primary
- **Resina de nebulosa** (`ember`): la resina principal del set y la acción primaria. Relleno del único botón relleno de cada tarjeta, FAB, indicador de pestaña (3 px), barra de progreso, base del indicador de la barra de navegación y de los segmentos seleccionados (al 28 %), y color de los botones de texto cuando lee sobre la página. Su texto sobre ella (`on-ember`) es el más legible entre el texto, el fondo, blanco y negro: negro en oscuro, blanco en claro.

### Secondary
- **Purpurina dorada** (`old-gold`): **lo que espera tu decisión o es tu turno**, y nada más (ver The Reserved Gold Rule). "Por aprobar" de la Mesa del DM, las insignias de avisos de Inicio, el descanso pedido que espera al DM, el nivel concedido que espera al jugador, los mensajes sin leer, los personajes sin asignar y las invitaciones; la inspiración (el recurso del turno) y el canto de los pips. Además, la purpurina de la marca: los destellos de la resina, el estallido del 20 natural y las celebraciones, y la anotación "rol de mesa" del logo. Como `secondary` del esquema de Material.

### Tertiary
- **Azul hielo** (`arcane`): magia y conjuros; el remolino de la resina; los PG temporales ("+3 temp"); el tipo "Reacción"; lo que avisa sin pedir nada: la franja "Reconectando…", el "Quizás" de una respuesta a una sesión, los paquetes que faltan al importar y lo bloqueado de una selección.

### Semánticos
- **Verde abismo** (`moss`): curación y éxito. Botón tonal "Curar", éxitos de salvación contra muerte, pulso cuando los PG suben, el sello "En vivo" de la barra de la campaña.
- **Rosa sangre de dragón** (`blood`): daño y peligro. Botón tonal "Daño", fallos de salvación contra muerte, cifra de PG al 25 % o menos, temblor tintado cuando los PG bajan. El `error` del esquema es `blood` movido hacia el texto hasta leer AA sobre la página.

Cada acento tiene una variante de texto (`emberText`, `mossText`, `bloodText`, `arcaneText`, `oldGoldText`): el propio acento cuando ya alcanza 4,5:1 sobre página, tarjeta y superficie elevada; si no, desplazado hacia `bone` lo justo. Para etiquetas y cifras en color se usa siempre la variante de texto, nunca el acento crudo.

### Neutral
- **Noche** (`obsidian`): fondo de página (en claro, lavanda pálida). Con grano opcional al 5 % ("Texturas" en Personalización).
- **Tinta violeta** (`stone`): tarjetas, diálogos y hojas inferiores.
- **Tinta elevada** (`stone-raised`): barra superior, barra de navegación, menús, tarjetas secundarias y pista de la barra de PG.
- **Hueso lavanda** (`bone`): texto principal; fondo invertido del snack bar.
- **Hueso apagado** (`bone-muted`): texto secundario, pestañas no seleccionadas, borde de los botones contorneados (al 55 %).
- **Línea del set** (`rune`): filetes de tarjetas, barras y menús (al 80 %), divisores, borde de chips y segmentos.

### Sets de resina

Seis sets en "Personalización", cada uno con variante oscura y clara; el modo elige la variante. Los roles semánticos conservan su significado en todos. Las claves del enum (`ember`, `graphite`, `gold`, `forest`, `arcane`, `blood`) vienen de la primera identidad y no se renombran.

| Set (clave) | Carácter | Fondo / tarjeta (oscuro) | Resina `ember` oscuro / claro | `oldGold` oscuro |
|---|---|---|---|---|
| **Nebulosa** (`ember`, por defecto) | Violeta de nebulosa con purpurina dorada | #0F0A1C / #1A1330 | #B77CFF / #6A2FC4 | #F3C55A |
| **Ónix** (`graphite`) | Resina negra con vetas plateadas; la sobria | #0C0C10 / #17171D | #D9D3FF / #3F3A80 | #CFC6A4 |
| **Ámbar** (`gold`) | Miel con inclusiones doradas | #140D04 / #231708 | #FFB547 / #8A4E00 | #FFE08A |
| **Abismo** (`forest`) | Verde de las profundidades con oro | #071513 / #0F2420 | #3FE0B0 / #0B6E55 | #E8C766 |
| **Glaciar** (`arcane`) | Azul hielo con remolinos lilas | #06101C / #0D1C30 | #7FD0FF / #0D5A94 | #E9D8A6 |
| **Sangre de dragón** (`blood`) | Carmesí con brasas y purpurina | #16070B / #260E15 | #FF5577 / #A3122F | #FFD36B |

Los valores completos de las doce variantes están en `.impeccable/design.json` (`extensions.resinSets`) y su fuente es `app/packages/core/lib/core/theme/palettes.dart`. En Sangre de dragón, donde la resina ya es carmesí, `blood` (daño) pasa a naranja brasa (#FF8C42 / #9A3A00) para seguir distinguiéndose de la acción. Ónix es el único set que no recomienda colores de clase.

### Acentos de clase

Las doce clases del SRD tienen un tono propio (`class_theme.dart`), con variante oscura al 20 % hacia blanco. Nunca se pintan en crudo: `readableClassAccent` usa `readableOn` para moverlo hacia `bone` hasta 3:1 sobre `stone` y `stone-raised` del set activo. Solo tiñen la cabecera del personaje y los paneles de clase (`ClassAccent`, que lo inyecta como `primary`). Con los colores de clase apagados, o sin clase del SRD, el acento es la resina del set (`ember`).

### Named Rules

**The Color-Works Rule.** Cada acento tiene un oficio: `ember` actúa, `blood` hiere, `moss` cura, `arcane` es magia, `old-gold` es lo que espera tu decisión o tu turno. Un color fuera de su oficio es un error.

**The Reserved Gold Rule.** El dorado solo dice "espera tu decisión" o "es tu turno". No es ornamento ni marca de sección: ni bordes de tarjeta, ni filetes, ni cabeceras, ni iconos de sección (van en `bone-muted`), ni dinero, ni pasos completados. Los filetes son siempre `rune`; la única superficie con filete y título dorados de una pantalla es la que espera una decisión ("Por aprobar"). Todo elemento dorado va dentro de un `ReservedGold` (`app/packages/core/lib/core/theme/reserved_gold.dart`) con su motivo (`pending`, `turn` o `brand` para la marca), y un test recorre Inicio, Mesa del DM y Mi sesión, en oscuro y en claro, y falla si encuentra dorado fuera de uno. La purpurina de la resina, del 20 natural y de las celebraciones es parte del gesto propio y no cuenta.

**The Tokens-Only Rule.** Ningún color fijo fuera de los tokens. Todo color sale de `context.tokens`, del `ColorScheme` derivado o de una función de legibilidad (`readableOn`, `bestOn`, `tonalButtonColors`). Las excepciones admitidas son el negro de sombra y scrim, los candidatos blanco/negro de `bestOn` (insignias, texto sobre el acento de clase), las mezclas de un token hacia blanco o negro en las animaciones, los velos sobre una imagen del usuario (botones de la portada de lore, etiquetas del mapa con sombra de texto negra) y los doce tonos de clase de `class_theme.dart`, que son datos y siempre pasan por `readableClassAccent`.

**The Money-Is-Not-Gold Rule.** El dinero se escribe con las abreviaturas españolas de las monedas (pc, pp, pe, po, ppt; ver "Términos y monedas") en cifras tabulares y en el color del texto. Que la moneda se llame "oro" no le da el dorado.

## Typography

**Display Font:** Cinzel (variable 400–900, con caída a la fuente del cuerpo)
**Body Font:** Atkinson Hyperlegible Next (variable 200–800; caída a Roboto, la del sistema)

**Character:** una romana epigráfica de inscripción para los nombres propios del mundo (personajes, cabeceras de sección, "TRPG") frente a una sans de máxima legibilidad para todo lo que se opera. El contraste es de oficio: Cinzel nombra, Atkinson informa.

Los tamaños son los de Material 3 por defecto (solo cambian familia, peso y color) para que los layouts conserven sus métricas y escalen con la letra del sistema. Las fuentes variables fijan siempre el eje `wght` explícitamente. El usuario puede cambiar el par en "Personalización" (títulos: Almendra, Cinzel, IM Fell English o la del cuerpo; cuerpo: Source Sans 3, Atkinson, Lora o la del sistema); por defecto es Cinzel + Atkinson.

### Hierarchy
- **Display** (Cinzel 400, 36–57 px): títulos grandes poco frecuentes.
- **Headline** (Cinzel 700, 24–32 px): cabeceras de pantalla.
- **Title** (Cinzel 700, 22 px; 21 px en la barra superior): nombre del personaje y títulos de barra y diálogo.
- **Title de campaña** (Cinzel 700, 16 px, `titleMedium` con interlineado 1.2): el nombre de la campaña en su barra, para que uno de unos 35 caracteres quepa en dos líneas a 400 dp también a 1.3x. En las tarjetas de Inicio, el mismo tamaño en Cinzel 400, para que el nombre no pese más que el personaje y los avisos.
- **Title de sección** (Cinzel 700, 16 px): `SectionHeader` ("Ataques", "Guerrero (nivel 3)"), alineado a la izquierda.
- **Cifra de PG** (Atkinson 600, 28 px, interlineado 1.1, tabulares): "20 / 28"; el máximo en `bone-muted`.
- **Body** (Atkinson 400, 16 / 14 px): texto de reglas y descripciones; `bodySmall` (12 px) en `bone-muted`.
- **Label** (Atkinson 600, 11–14 px): botones, chips, navegación. Pestañas a 15 px (700 seleccionada, 600 no).
- **Etiqueta de navegación** (Atkinson 600, 12 px; 700 la seleccionada del rail): barra inferior y rail.
- **Insignia** (Atkinson 700, 11 px): la cuenta de las insignias doradas.

### Named Rules

**The Controls-Read Rule.** Pestañas, botones, chips, desplegables y todo control usan la fuente del cuerpo, nunca Cinzel. Cinzel es para nombres y cabeceras. Los desplegables (`DropdownButtonFormField`, `DropdownButton`) toman por defecto `titleMedium`, que es Cinzel, y Flutter no ofrece tema para ellos: cada uno pasa `controlTextStyle(context)` (`bodyLarge`) como `style`. Las opciones elegibles (tarjetas de raza, clase, subraza y arquetipo; las opciones y los encabezados de elección del equipo inicial) también son controles: su título va en `optionTitleStyle(context)` (Atkinson 700 al tamaño de `bodyLarge`), nunca en las versalitas de Cinzel.

**The Drawn-Arrow Rule.** La flecha de "de → a" ("Fuerza 15 (+2) → 17 (+3)", "Nivel 3 → 4") no existe en las fuentes empaquetadas y caería a otra fuente: el texto la guarda como `→` y `ArrowText` la dibuja con el icono propio `AppIcons.arrowRight`, al tamaño y en el color del texto.

**The Tabular Figures Rule.** Todo número que cambia en su sitio (PG, ranuras, usos, oro, modificadores) va en `AppTypography.numeric`: Atkinson 600 con cifras tabulares, para que los dígitos no bailen.

## Layout

Una columna a todo el ancho del teléfono, en vertical. Las tarjetas tienen un margen de 16 px a los lados y 8 px entre ellas; las cabeceras de sección, 20 px arriba y 8 px abajo con 16 px laterales. El ritmo interno es de 4 y 8 px.

La pantalla de combate es la referencia: barra superior con el nombre en Cinzel y "Clase nivel · Raza"; pestañas Combate / Detalle; la banda de vida (cifra de PG con "+N temp" en la misma línea, barra de PG a todo el ancho, fila etiquetada `[− Daño] [cantidad] [+ Curar]`); estados; pestañas desplazables Acciones · Conjuros · Recursos · Estado; tarjetas. El botón de dados va abajo a la derecha, en su franja bajo el contenido (ver The Dice-Dock Rule).

Con letra grande o poco ancho, la acción de una fila baja a la fila de botones en vez de comprimir el texto (verificado a 1.3x en 340 y 400 dp). Ninguna tarjeta crece por una descripción larga: ver "Descripciones largas".

**The Balanced-Grid Rule.** Las fichas de la hoja (`StatTileGrid`) son iguales, de 104 dp de alto y como mucho 180 de ancho, al menos 3 por fila y hasta 6. Las filas se reparten equilibradas: nueve fichas van en 5 + 4 o en 3 × 3, nunca 6 + 3; seis, en 6 o en 3 + 3, nunca 4 + 2. Las rejillas del mismo ancho comparten el ancho de ficha (el de una fila llena) para alinearse; si eso dejara una última fila de 1 o 2 fichas, manda no dejarla, aunque haga falta bajar a 2 columnas más anchas. Combate y el estado del momento (PG actuales, temporales, inspiración) forman una sola rejilla, para no dejar una fila huérfana debajo.

**The FAB-Clearance Rule.** Toda lista que corre bajo el botón de dados (o un FAB extendido) termina con un relleno inferior de `fabClearance` (96 dp: los 56 del dado más su margen de 16 y aire) sumado al inset del sistema, para que la última entrada, "Ver más" incluido, quede libre del botón. Las páginas de detalle sin FAB (`DetailList`) terminan con 24 dp.

**The Dice-Dock Rule.** El botón de dados nunca tapa un control de la hoja, ni en reposo ni al final de la lista. En la hoja del personaje (Combate y todas las pestañas de Detalle, inventario incluido) el dado no flota sobre el contenido: va en una franja propia bajo él (`DiceDock`, `diceDockHeight` = 72 dp: el dado de 56 con 8 arriba y abajo, más el inset del sistema), en el color de la página, cerrada arriba por un filete `rune` al 80 % y con el dado al final, a 16 dp del borde. Las listas de la hoja terminan entonces con los 24 dp de una página de detalle (`sheetListBottomPadding`). En una pantalla baja (un teléfono en apaisado, `isShortScreen`), donde la franja quitaría demasiada altura, el dado vuelve a flotar y las listas recuperan `fabClearance`. Verificado por test a 400 × 860, a 1.0 y 1.3x, en Combate e Inventario, en reposo y al final: ninguna respuesta táctil habilitada (botón, fila, chip) asoma bajo el dado.

### Ventanas anchas (tablet y escritorio)

El teléfono es la referencia y no cambia. El núcleo adapta el resto con `AdaptiveScaffold` (`app/packages/core/lib/core/ui/adaptive_scaffold.dart`):
- **840 dp o más** (`AdaptiveBreakpoints.rail`): un `NavigationRail` a la izquierda sustituye a la barra inferior, con los mismos destinos (y las mismas claves), el mismo indicador (`ember` al 28 %), los destinos agrupados arriba y las etiquetas siempre visibles; separado del contenido por un filete vertical `rune` de 1 px. La barra y el rail limitan su escala de letra a 1.15x; el resto de la pantalla sigue la del sistema.
- **1200 dp o más** (`AdaptiveBreakpoints.twoPanes`, `ListDetailLayout`): Personajes, Lore y Mapas muestran la lista (420 dp) y el detalle a la vez, separados por un filete `rune`; el detalle lleva su propio navegador, sin flecha atrás; el elemento abierto lleva un borde de 2 px en `ember` si es una tarjeta (Personajes) o el estado seleccionado de la fila si es una lista (Lore, Mapas) y el panel vacío dice qué elegir en `bone-muted`. La Mesa del DM va en dos columnas (ver "Mesa del DM").
- El escritorio (`desktop/`, ADR 0014) es el mismo diseño con una ventana mínima de 1100×700.

## Elevation & Depth

Plano por defecto, con capas tonales: noche (`obsidian`) < tarjeta (`stone`) < superficie elevada (`stone-raised`). Tarjetas, barra superior, diálogos y hojas tienen elevación 0 y tinte de superficie transparente; la separación la hacen el tono y un filete de 1 px en `rune` al 80 %. El grano de la página (puntos de `bone` al 5 %, en mosaico de 128 px) es opcional y se apaga con "Texturas".

### Shadow Vocabulary
- **FAB estándar** (elevación 3; 4 al pasar, 2 al pulsar): el FAB genérico de Material.
- **Botón de dados** (elevación 0 en todos los estados): el dado de resina no lleva sombra ni anillo.

### Named Rules

**The Tone-Not-Shadow Rule.** La profundidad se da con tono y filete, no con sombras. Si una superficie necesita destacar, sube un escalón tonal.

## Shapes

Resina pulida, no piedra tallada: esquinas redondeadas, sin cortes ni bordes de pincel. Los controles van a 10 px, las tarjetas, las islas del mapa y el chip de tipo de acción a 12 px, el dado y el FAB a 16 px, los diálogos a 20 px; los chips de filtro y de requisito a 8 px, barra de PG a 6 px, indicador de pestaña con 3 px arriba, insignias en píldora. Los campos de texto conservan el contorno de Material (4 px). El retrato es un círculo dentro de un aro de resina de 3 px.

## Components

### Buttons
Directos y etiquetados: cada botón dice lo que hace ("Tirar ataque", "Daño", "Curar").
- **Shape:** esquinas suaves (10 px); objetivo táctil mínimo de 48 dp.
- **Relleno (primario):** `ember` con `on-ember`, Atkinson 600. **Uno solo por tarjeta, pantalla o grupo** (verificado por test); en una lista de peticiones, uno por fila ("Aprobar").
- **Tonal (secundario):** `FilledButton.tonal` con `tonalButtonStyle(context, tone:)`. En oscuro, el tono al 24 % sobre `stone`; en claro, al 40 % sobre un gris de la luminosidad de la tarjeta para conservar el matiz. El texto es el tono movido hasta AA sobre ese fondo. Sin `tone`, la resina principal ("Tirar daño"); con `tone: blood` es "Daño"; con `tone: moss`, "Curar". Deshabilitado: `bone` al 12 % de fondo y al 38 % de texto.
- **Contorneado:** texto `bone`, borde `bone-muted` al 55 % (variantes como "Dos manos", "Crítico").
- **Texto:** el primer color que lee AA sobre la página entre `ember`, `blood` y `bone` ("+ Estado", "Ver más").

### Chips
- **Chips de un objeto del inventario** ("Equipado", "Sintonizado", "Cargas"): van en un grupo propio detrás de la categoría; si no caben a su lado, bajan juntos a la línea siguiente y ninguno queda solo (verificado a 1.3x).
- **Filtro (tema):** fondo transparente, borde de 1 px en `rune`, 8 px de radio, `labelLarge` (Atkinson 600). Seleccionado: `ember` al 28 % sobre `stone` con la marca en `bone`, nunca el dorado.
- **Tipo de acción** (`ActionTypeChip`): icono propio y etiqueta, fondo del tono al 16 %, borde del tono al 60 % y **12 px de radio** (más redondo que el de filtro, para leerse como sello y no como control). Acción en `ember` (espada), Reacción en `arcane` (escudo), Otro en `bone-muted` (reloj, o la duración: "10 minutos") y Acción adicional (rayo) en un tono propio (`ActionKind.bonusActionTone`): la resina del set girada al matiz más alejado de `ember`, `arcane`, `moss`, `blood` y `old-gold`, a 40° o más de todos en los doce sets (verificado por test); en Nebulosa, un verde lima. El texto es el tono movido hacia `bone` hasta AA sobre el fondo tintado en las tres superficies. `labelMedium`; la variante compacta (`labelSmall`, icono de 12) acompaña el tiempo de lanzamiento en las filas de conjuros. Nunca se recorta: en una fila estrecha el texto baja de línea.

### Insignias
Las cuentas (por aprobar, mensajes sin leer, invitaciones) dicen que algo espera tu decisión: fondo `old-gold`, texto el más legible entre `obsidian`, `bone`, negro y blanco (negro en oscuro, blanco en claro), Atkinson 700 a 11 px, en píldora. Toda insignia va dentro de un `ReservedGold(reason: pending)`; las de la barra de navegación, sobre el icono del destino.

Las insignias de estado no esperan nada y no llevan dorado ni un marrón derivado de él (el `secondaryContainer` del esquema): "Hecha" de una sesión va en `bone-muted` sobre `stone-raised` con filete `rune`; "Cancelada", en el contenedor de error.

### Inputs / Fields
- **Style:** el campo contorneado de Material (`OutlineInputBorder`, 4 px), contorno en `rune`, etiqueta flotante en `bone-muted`, valor en `bone` con `bodyLarge`.
- **Focus:** contorno de 2 px en `ember`. **Error:** el `error` del esquema (`blood` legible).
- **Desplegables:** el valor y el menú pasan `controlTextStyle(context)`; sin él saldrían en Cinzel (ver The Controls-Read Rule).
- **Dinero:** un solo campo en piezas de oro, con la etiqueta "Dinero (po)" y el sufijo "po".

### Cards / Containers
- **Corner Style:** 12 px.
- **Background:** `stone`; secundarias en `stone-raised`.
- **Shadow Strategy:** ninguna (ver Elevation & Depth).
- **Border:** 1 px en `rune` al 80 %. Nunca dorado.
- **Internal Padding:** 16 px; margen exterior 16 × 8 px.

### Navigation
- **Barra superior:** `stone-raised`, título centrado en Cinzel 21 px, filete inferior en `rune`.
- **Título largo:** `fittingTitleAppBar` mide el título con la letra del sistema y, si no cabe en una línea de la barra, lo pone en `titleMedium` (Cinzel 700, 16 px, interlineado 1.2) en hasta dos líneas y la barra crece con él, como la de una campaña. Lo usan la subida de nivel ("Subir de nivel · Brenna Alzafuego") y la tienda; nada se recorta a 1.3x en 400 dp (verificado por test con las fuentes reales).
- **Barra de una campaña:** flecha atrás estándar con tooltip "Campañas" (el Atrás del sistema hace lo mismo tras volver a la pestaña del rol); el nombre de la campaña en `titleMedium` (Cinzel 700, 16 px) con el rol debajo ("Mesa del DM", "Jugador") en `labelMedium` y `bone-muted`, y el sello "En vivo" de 14 px a su derecha, en la misma línea; el nombre baja a una segunda línea antes de recortarse y la barra crece con él (un nombre de 35 caracteres cabe en dos líneas a 400 dp, a 1.0 y 1.3x, verificado por test con las fuentes reales). Como máximo **una** acción visible con icono, la más usada del rol: "Por aprobar" con la cuenta de descansos y solicitudes (DM) o "Mensajes" con los no leídos (jugador). El resto va al menú de desbordamiento, cada entrada con icono y texto. El sello "En vivo" es estado, no acción: va junto al rol, no entre las acciones.
- **Pestañas:** indicador de 3 px en `ember` del ancho de la etiqueta; seleccionada en `bone` 700, resto en `bone-muted` 600, 15 px.
- **Barra de navegación:** `stone-raised`, indicador en `ember` al 28 %, etiquetas en Atkinson 600 a 12 px. Desde 840 dp, el rail con el mismo tema (`navigationRail`: iconos y etiquetas seleccionados en `bone` 700, resto en `bone-muted` 600). La barra y el rail limitan su escala de letra a 1.15x (`navigationBarMaxTextScale`, con `MediaQuery.withClampedTextScaling`) para que ninguna etiqueta se parta en dos líneas a 1.3x en 400 dp; el resto de la pantalla sigue la del sistema.
- **Transición de página:** fundido con desplazamiento, 220 ms, `easeOutCubic` (deslizamiento de Cupertino en iOS/macOS).

### Banda de vida (firma)
La cifra de PG grande y tabular, "+N temp" en `arcane` en la misma línea (o un "+ temp" discreto que los añade), la barra de PG de 12 px a todo el ancho sobre pista `stone-raised` y rellena de resina, y la fila `[− Daño] [cantidad] [+ Curar]`. Al 25 % de PG o menos la cifra pasa a `bloodText` y la resina se oscurece (profundidad 0,7). A 0 PG las salvaciones contra muerte ocupan el lugar de la barra (éxitos en `moss`, fallos en `blood`). Cuando los PG bajan, la banda tiembla tintada de `blood`; cuando suben, pulsa en `moss`.

### Relleno de resina (gesto propio)
`ResinSurface` pinta la forma con la resina del set: un barrido descentrado de `ember` y `arcane` sobre la noche (con semilla, estable entre frames), un brillo de `bone` al 16 % desde arriba (la luz de la mesa) y hasta 48 destellos de `old-gold` al 85 %. Solo en cuatro lugares: la barra de PG, el botón de dados (dado de resina de 56 dp, radio 16, d20 en `bone`, sin sombra), el aro del retrato (3 px, purpurina al 60 %) y el logo.

### Marca
El símbolo es un d20 de resina Nebulosa con una "T" grabada en oro (`app/assets/brand/opentrpg-mark.svg`, el mismo que el icono del lanzador). El logotipo se compone con texto: "Open" en Atkinson 700 y `bone`, "TRPG" en Cinzel 700 y `emberText`, y "rol de mesa" encima de "TRPG" como anotación *ruby* (Atkinson 600 al 34 % del tamaño, `oldGoldText`, minúsculas, sin espaciado, nunca más ancha que "TRPG").

### Mesa del DM
De arriba abajo: **Por aprobar** (solo si hay algo; filete y título en `old-gold`, las tres primeras peticiones con su resumen de una línea, "Revisar" de texto y "Aprobar" relleno en cada fila, que bajan bajo el resumen en vez de comprimirlo; "Ver todas (N)" con el total, que despliega el resto en el sitio, y "Ver solicitudes de cambio (N)" a su lista), **Grupo** (una tarjeta con una fila por personaje: casilla para las acciones de grupo, retrato de 36 dp en un aro de resina de 2 px, nombre, clase y nivel, barra de PG de 6 px rellena de resina que pasa a `blood` con un 25 % o menos, y los PG en cifras tabulares, en `bloodText` en ese caso; tocar la fila abre la hoja), **Acciones de grupo** (tonales en una cuadrícula de 2 columnas, 48 dp de alto; una fila si cada botón tiene 140 dp, y 3 columnas entre medias) y después botín, tiendas y la próxima sesión. Desde 1200 dp, en dos columnas: Por aprobar y Grupo a la izquierda; acciones, botín, tiendas y próxima sesión a la derecha, cada una con su desplazamiento.

### Mesa del mapa (escritorio)
Para el DM con 1200 dp o más, el mapa ocupa la ventana y los controles flotan en **islas**: `stone-raised` al 94 % con filete `rune` y radio de tarjeta (12 px), sin sombra. Arriba a la izquierda, volver, el nombre del mapa en Cinzel y la lista de mapas con buscador; arriba a la derecha, **la mesa**: una línea que siempre dice qué muestra la TV, "Llevar a la mesa" (el único botón relleno), "Pausa" tonal, "Apagar" / "Encender" de texto y "Ver como jugadores" contorneado; abajo, Mover, Nuevo punto, Revelar y Cubrir (segmentos), el tamaño del pincel en cifras tabulares, "Deshacer" y el estado de la niebla. El pincel se ve como un círculo de 1,5 px en `bone` (Revelar) o `bone-muted` (Cubrir). Cuando lo que ve el DM es lo que muestra la mesa, un borde de 3 px y el sello "En vivo en la mesa" en `moss` (el verde de "En vivo"). Atajos de una letra desde un registro que también genera la hoja de "?"; no hacen nada mientras escribes.

La ventana de la mesa (TV o proyector) es siempre oscura, en el set del DM: el mapa encuadrado como lo dejó el DM, la niebla opaca y solo los puntos que verían los jugadores. Sin escena o en pausa, el símbolo al 60 % sobre la noche del set; nunca un mapa sin "Llevar a la mesa".

### Inicio
Arriba, la tarjeta **Próxima sesión**: campaña y número, fecha y hora en cifras tabulares, confirmados y tu respuesta, y la acción principal rellena: "Abrir a" y tu personaje (jugador) o "Abrir la mesa" (DM). Después las invitaciones y **Tus campañas**: cada tarjeta con el nombre en Cinzel 400, tu personaje o "Diriges · N jugadores" en `bone-muted`, y una insignia en `old-gold` con lo que te espera allí (por aprobar o mensajes sin leer). El servidor y la versión no salen en Inicio: viven en Perfil › Servidor.

Sin campañas ni invitaciones, Inicio no muestra el botón flotante: el estado vacío explica qué hacer ("Crea una para dirigirla o importa una que ya tengas. Si tu DM te invita, la verás aquí.") y lleva las acciones reales, "Nueva campaña" (la única rellena) e "Importar campaña" (contorneado).

### Estados vacíos
Toda lista vacía dice qué contendrá y cómo se llena, con `EmptyState` (`app/packages/core/lib/core/ui/empty_state.dart`): icono propio en `bone-muted`, título, una línea útil en `bone-muted` y, si la acción no está ya a la vista (un FAB), la acción principal (un relleno como mucho). El inventario vacío ("La mochila está vacía") lleva "Añadir objeto" tonal dentro; Personajes y la tienda vacía nombran la acción que ya está en pantalla.

### Tienda
Una cabecera fija en `stone` con filete `rune` dice el dinero del personaje que compra ("Tienes 8 ppt 7 po 3 pp 5 pc", la cifra en `AppTypography.numeric`). Con dos personajes o más, debajo, "Compras con [nombre ▾]": un desplegable sin subrayado, de 48 dp y con `controlTextStyle`, que elige quién compra; al cambiarlo, el dinero de la cabecera y lo que cada fila alcanza se recalculan, y el diálogo de compra ya no pregunta el personaje ("Compra Brenna"), solo la cantidad. Cada fila: nombre, precio en cifras tabulares y stock, y "Comprar" **tonal** (ningún botón relleno en la lista). Lo que el comprador no puede pagar no se esconde: nombre y precio al 60 % y una línea en `bodySmall` `bone-muted` con lo que falta en la unidad del precio, redondeado hacia arriba a la moneda más pequeña del precio y en cifras tabulares ("Te faltan 263 po" para un precio de 350 po con 87 po 3 pp 5 pc; un precio de "2 po 5 pp" redondea a la plata), sin partir una moneda de su cifra. Se elige el redondeo y no el cambio exacto porque se lee de un vistazo y dice lo que hay que reunir. En esa fila "Comprar" está **deshabilitado**, y un toque en él lo explica en un tooltip ("Brenna tiene 87 po 3 pp 5 pc y esto cuesta 350 po: le faltan 263 po."); en el diálogo, "Comprar" también se deshabilita si la cantidad elegida pasa del dinero. Vale igual para el DM: el servidor no deja comprar sin dinero a nadie. Mientras el dinero no se conoce, el botón queda activo y el servidor tiene la última palabra.

### Asistente de creación
- **Indicador de pasos:** un icono propio por paso (nombre pluma, raza capucha, clase espada, características d20, trasfondo libro, personalidad corazón, elecciones de origen brújula, dote destellos, equipo mochila, hechizos grimorio, revisión pergamino; verificado por test que no se repiten) y debajo "Paso N de M · Nombre", con 12 dp arriba y 8 abajo; las páginas del paso empiezan bajo ese hueco y se recortan en su borde superior (también en la subida de nivel). **El total no cambia al elegir clase**: el indicador muestra desde el principio todos los pasos (solo la dote inicial depende de la campaña, conocida al abrir); los que no aplican al personaje (Hechizos de una clase que no lanza, las elecciones de origen cuando nada pregunta) quedan en su sitio, huecos con filete `rune` y el icono al 38 %, con el tooltip "…: no aplica", y el asistente los salta. Cada punto vive en una celda de al menos 48 × 48 dp que es toda zona táctil (`StepRail`, también en la subida de nivel): si caben, las celdas se reparten el ancho; si no (once pasos en 400 dp), el indicador se desplaza en horizontal con celdas de 48 dp y mantiene a la vista el paso actual (verificado por test).
- **Tarjetas de opción** (raza, subraza, clase, arquetipo) con el título en `optionTitleStyle`.
- **Equipo inicial:** una opción de un solo objeto lo nombra una vez ("Cota de malla", con su detalle en la misma línea). Una frase que el glosario no conoce se compone en español a partir de los datos de la opción, las categorías a elegir y después los objetos, cada uno con su número ("Un arma marcial y un escudo", "Dos armas marciales", "Una armadura de cuero, un arco largo y 20 flechas"; del uno al diez en letra), con la frase original debajo en `bodySmall` `bone-muted`; si le falta un dato (un objeto o una categoría sin traducción), se queda como viene. Los encabezados de elección van en `labelLarge` (Atkinson) con esos mismos títulos compuestos: "(a) un arma marcial y un escudo o (b) dos armas marciales"; si una opción no se compone, la descripción original. Las categorías también ("Elegir 2: armas marciales").
- **Método de características:** segmentos de una palabra (Puntos, Matriz, Tirada, Manual), con el nombre completo en el tooltip y la explicación del método debajo en `bodySmall`; nunca varias líneas por segmento.

### Fichas del compendio
Hechizo, clase y objeto abren con sus datos clave en una **rejilla** (`FactGrid`): una tarjeta `stone` con filete `rune` y celdas de etiqueta (`labelMedium`, `bone-muted`) sobre valor (`bodyLarge`, `bone`), dos por fila en el teléfono y tres desde 600 dp; un valor que no cabe en dos líneas de su celda ocupa la fila, y lo que no tiene valor no sale (nada de "Coste: —"). Las listas largas (clases de un hechizo, etiquetas) siguen como líneas "Etiqueta: valor". La descripción (`Paragraphs`) se limita a una medida de lectura de 640 dp. La tabla de niveles de la clase se desplaza en horizontal y lo indica con un degradado hacia el color de la página en el borde donde queda más (`HorizontalScrollHint`), que desaparece al llegar al extremo. Un subtipo que ya dice qué es el objeto ("Objeto maravilloso") va solo, sin "Objeto mágico ·" delante.

### Descripciones largas
Las descripciones de contenido (rasgos de miles de caracteres) nunca hacen crecer una tarjeta: `ClampedDescription` las recorta a 3 líneas con elipsis y, si no caben, ofrece un "Ver más" de 48 dp que abre el texto completo en una hoja de lectura inferior (un párrafo por línea en blanco). Si el texto cabe, no hay "Ver más". En el asistente de subida de nivel, los párrafos se recortan igual con "Ver más" / "Ver menos" en el sitio.

### Requisitos y disparadores
Lo que el servidor del sistema evalúa (ADR 0010) se muestra con los componentes del núcleo (`requirement_chips.dart`), iguales para cualquier sistema:
- **`RequirementChips`**: un chip por requisito, con borde de 1 px en el color del estado al 60 %, 8 px de radio, icono de 16 px y `labelMedium` (Atkinson 600, 12 px) sin espaciado, que se parte en varias líneas y nunca se recorta. Los cuatro estados se distinguen también sin color: marca y `mossText` (cumple), cruz y "Falta: Nivel 5 (tienes 3)" en `bloodText`, interrogación y "… · Lo decide el DM" en `arcaneText` (narrativo), guion y "… · Sin datos" en `bone-muted` (sin datos nunca se pinta como no cumplido).
- **"Se activa: …"** (`TriggerLine`) bajo el título, con el prefijo en `arcaneText`; si no cabe, baja de línea en vez de cortarse.
- **Lo no disponible no se esconde** (`ConditionedEntry`): título, subtítulo y descripción al 60 % de opacidad, los chips a pleno contraste para decir qué falta, y sin botón de uso.
- **"Disponibles ahora"** (`AvailableNowFilter`, chip de filtro de 48 dp) junto al buscador de las listas largas: rasgos, opciones, dotes y conjuros.
- **"Usos: 2 de 3 · Descanso largo"** (`ElementUsesLine`): una línea de texto en `bodySmall` con cifras tabulares que se parte como texto; el máximo abre su desglose con un toque (`StatValue` en línea) cuando lo tiene.
- Los requisitos y el disparador quedan fuera del recorte de 3 líneas de la descripción.

### Términos y monedas
La interfaz habla español también en el vocabulario de D&D (`app/packages/dnd5e/lib/i18n/glossary.dart`, ADR 0013): clases, subclases, razas, tipos de daño, propiedades y categorías de armas y armaduras, objetos comunes, estados, escuelas, tamaños, tipos de criatura, idiomas y monedas, con el nombre que da el paquete de contenido (`localizedNames`) por delante del glosario. Lo que el glosario no conoce muestra el nombre original, nunca un hueco ni la clave. Los nombres propios del contenido (conjuros, rasgos, dotes, objetos mágicos) y los textos de reglas se quedan como los da el SRD ("Fireball · Nivel 3 · Evocación"). La excepción son los rasgos de clase del SRD que los paneles de combate nombran (`glossaryFeatures`: "Segundo aliento", "Oleada de acción"): el panel y la pestaña Rasgos los muestran igual, en español y con el original atenuado en cursiva detrás (`OriginalNameSuffix`, el estilo del compendio): "Segundo aliento · *Second Wind*", "Oleada de acción (2 usos) · *Action Surge (2 uses)*". Un rasgo que el glosario no conoce, una opción con dos puntos ("Channel Divinity: Turn Undead") o uno de un paquete se queda con su nombre. Como etiqueta, la primera letra en mayúscula ("Envenenado", "Espada larga").
- **Equipo de aventura:** todo el equipo mundano del grupo "Adventuring Gear" del SRD (cuerdas, raciones, antorchas, mochila, paquetes, canalizadores, munición) está en el glosario, con la medida entre paréntesis ("Cuerda de cáñamo (50 pies)"); la tienda lo busca por índice y por nombre (cobertura verificada por test contra el seed). Los objetos mágicos se quedan con el nombre del SRD aunque su nombre coincida con un término.
- **Dados:** con espacios alrededor del signo y el tipo de daño en español: "1d8 + 3 cortante".
- **Monedas:** abreviaturas españolas, de mayor a menor y en cifras tabulares: "1 ppt 5 po 5 pp" (platino `ppt`, oro `po`, electro `pe`, plata `pp`, cobre `pc`; ojo: la "pp" del SRD es platino y aquí es plata). Cero es "0 pc"; lo negativo lleva "-" delante. El dinero del personaje omite el electro; los precios del catálogo usan po, pp y pc salvo que se pidan todas.
- **Unidades de los hechizos:** tiempo de lanzamiento, alcance y duración con `spellMeasureLabel`: "1 acción", "1 acción adicional", "150 pies", "1 milla", "Hasta 1 minuto", "Concentración, hasta 1 hora", "Instantánea", "Personal", "Toque", "Personal (cono de 15 pies)"; cubre todos los valores del SRD (verificado por test). Lo que no conoce (la condición de una reacción, el texto de un paquete) se queda como viene. Los tipos de objeto mágico salen del glosario ("Objeto maravilloso", "Anillo", "Varita"…).
- **Buscar:** sin distinguir mayúsculas ni tildes, y por el término español además del inglés ("espada larga" encuentra Longsword).

### Movimiento y estados
- **Destello del 20 natural:** `GlitterBurst`, 28 copos de `old-gold` (uno de cada cuatro, un brillo de cuatro puntas) que salen del centro y se desvanecen en 520 ms (`easeOutCubic` el recorrido, `easeIn` la opacidad), **una sola vez**; otra tirada no destella.
- **Movimiento reducido:** con "Animaciones: Reducidas" o con la opción del sistema de quitar animaciones, nada se mueve: el destello aparece quieto a medio camino y las animaciones saltan a su estado final.
- **Deshabilitado:** `bone` al 12 % / 38 %; sin red, las escrituras se deshabilitan.
- **Deshacer en combate:** Daño, Curar, los PG temporales, añadir o quitar un estado, el agotamiento y perder la concentración dicen lo que pasó en un `SnackBar` de 5 s (`combatUndoDuration`, `persist: false`) con "Deshacer": "−7 PG a Thorin", "+5 PG a Thorin", "+3 PG temporales a Thorin", "Envenenado añadido", "Envenenado quitado", "Agotamiento: nivel 2", "Concentración perdida". Lo que el daño supuso para la concentración va en el mismo mensaje ("−24 PG a Thorin · Pierdes la concentración en Bless.", "… · 12 contra CD 12: mantienes la concentración en Bless."). Deshacer (`planUndo`) devuelve solo lo que tocó ese cambio (PG, temporales, salvaciones de muerte, agotamiento, los estados añadidos o quitados y la concentración que terminó) con **una** escritura de auto-seguimiento (`PATCH …/combat`, que acepta `concentratingOnSpellIndex` para devolver la concentración); cada mensaje deshace solo el suyo. Si algo de lo que tocó cambió después (por esta mesa o por un evento en tiempo real), no escribe y dice "Thorin ha cambiado desde entonces: no se deshace."; sin red, "Necesitas conexión".

## Do's and Don'ts

### Do:
- **Do** poner un único botón relleno (`ember`) por tarjeta; las demás acciones, tonales con `tonalButtonStyle`.
- **Do** dar a daño y curación sus tonos (`tone: blood`, `tone: moss`) y etiquetas que digan lo que hacen ("Daño", "Curar").
- **Do** leer todo color de `context.tokens` o del `ColorScheme`, y usar las variantes `*Text` para texto en color.
- **Do** pasar los acentos de clase por `readableClassAccent` (`readableOn` a 3:1 sobre las tarjetas).
- **Do** usar Cinzel para nombres y cabeceras, y Atkinson Hyperlegible Next con cifras tabulares para todo lo operativo y los controles.
- **Do** recortar descripciones largas a 3 líneas con "Ver más" a una hoja de lectura.
- **Do** mantener objetivos táctiles de 48 dp y verificar a 1.3x que nada crítico se corta.
- **Do** respetar el movimiento reducido en toda animación nueva.
- **Do** pasar `controlTextStyle(context)` a todo desplegable.
- **Do** terminar con `fabClearance` toda lista que corre bajo el botón de dados.
- **Do** escribir las flechas "de → a" con `ArrowText`.
- **Do** mostrar términos de D&D y monedas con el glosario (`localizedTerm`, `formatCoins`) y dejar en inglés los nombres propios del SRD; los rasgos de clase de los paneles, con `featureLabel` / `featureTerm` y el original detrás.
- **Do** usar `AdaptiveScaffold` y `ListDetailLayout` para la navegación y las listas con detalle, en vez de decidir el ancho en cada pantalla.
- **Do** titular las opciones elegibles con `optionTitleStyle` y pasar a `fittingTitleAppBar` toda barra con un título que puede no caber.
- **Do** dar a cada lista vacía un `EmptyState` con una línea útil y su acción principal.

### Don't:
- **Don't** usar el dorado (`old-gold`) como borde, filete, icono de sección u ornamento; está reservado para lo que espera tu decisión o tu turno, dentro de un `ReservedGold`.
- **Don't** poner más de una acción con icono en la barra de una campaña; el resto, al menú con texto.
- **Don't** usar la resina (`ResinSurface`) fuera de la barra de PG, el botón de dados, el aro del retrato y el logo.
- **Don't** escribir un color fijo (`Color(0x…)`) en una pantalla; ningún color fuera de los tokens.
- **Don't** volver a la piel de obsidiana, brasa y pergamino con borde rúnico en todas las tarjetas.
- **Don't** caer en la hoja gris de app de banco con un acento tímido.
- **Don't** poner sombra ni anillo al botón de dados.
- **Don't** usar Cinzel en pestañas, botones o chips.
- **Don't** añadir una paleta o variante sin que pase el test de contraste AA.
- **Don't** pintar el dinero de dorado ni usar "gp"/"sp" en la interfaz.
- **Don't** escribir el carácter `→` en un `Text` suelto: cae a otra fuente.
- **Don't** dejar crecer la letra de la barra inferior o del rail por encima de 1.15x.
- **Don't** escribir a mano en un panel el nombre en español de un rasgo del SRD: sale del glosario, para que el panel y Rasgos digan lo mismo.
