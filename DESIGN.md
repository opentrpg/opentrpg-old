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

<!-- impeccable:design-map -->
Name: OpenTRPG
Colors: primary: ember #B77CFF; secondary: old-gold #F3C55A; tertiary: arcane #6CB8FF; neutral: obsidian #0F0A1C; semantic: moss #4ED39A; primary: ember-light #6A2FC4 (+18 more in the sidecar)
Fonts: Cinzel (display, headline, title, title-section); Atkinson Hyperlegible Next (hp-figure, numeric, body, body-small, label, tab, nav-label, badge)
Spacing: xs 4px, sm 8px, md 16px, lg 20px, touch 48px, fab-clearance 96px, list-pane 420px
Radius: field 4px, tab-indicator 3px, hp-bar 6px, chip 8px, control 10px, card 12px, resin 16px, dialog 20px, full 9999px
North Star: "El set de dados de resina sobre la mesa de noche"
Rules:
- The Color-Works Rule. Cada acento tiene un oficio: `ember` actúa, `blood` hiere, `moss` cura, `arcane` es magia, `old-gold` es lo que espera tu decisión o tu turno.
- (+9 more)
Elevation:
- FAB estándar (elevación 3; 4 al pasar, 2 al pulsar): el FAB genérico de Material.
- (+1 more)
Don't:
- Don't usar el dorado (`old-gold`) como borde, filete, icono de sección u ornamento; está reservado para lo que espera tu decisión o tu turno, dentro de un `ReservedGold`.
- Don't poner más de una acción con icono en la barra de una campaña; el resto, al menú con texto.
- Don't usar la resina (`ResinSurface`) fuera de la barra de PG, el botón de dados, el aro del retrato y el logo.
- Don't escribir un color fijo (`Color(0x…)`) en una pantalla; ningún color fuera de los tokens.
- Don't volver a la piel de obsidiana, brasa y pergamino con borde rúnico en todas las tarjetas.
- Don't caer en la hoja gris de app de banco con un acento tímido.
- Don't poner sombra ni anillo al botón de dados.
- Don't usar Cinzel en pestañas, botones o chips.
- Don't añadir una paleta o variante sin que pase el test de contraste AA.
- Don't pintar el dinero de dorado ni usar "gp"/"sp" en la interfaz.
- Don't escribir el carácter `→` en un `Text` suelto: cae a otra fuente.
- Don't dejar crecer la letra de la barra inferior o del rail por encima de 1.15x.
- (+1 more)
Map: .impeccable/design.json
Map: app/packages/core/lib/core/theme/palettes.dart
Map: app/packages/core/lib/core/theme/reserved_gold.dart
Map: app/packages/core/lib/core/ui/adaptive_scaffold.dart
Map: desktop/
Map: app/assets/brand/opentrpg-mark.svg
Map: app/packages/dnd5e/lib/i18n/glossary.dart
Full: .impeccable/design-full.md (read a section when you need its detail)
