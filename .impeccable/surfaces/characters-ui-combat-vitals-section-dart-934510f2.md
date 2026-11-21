---
version: 1
slug: "characters-ui-combat-vitals-section-dart-934510f2"
primary_target: "app/packages/dnd5e/lib/characters/ui/combat/vitals_section.dart"
related_targets: ["app/assets/icons"]
---

# Surface: pantalla de combate del personaje (y marca de la app)

Mode: operate. Audience: jugadores de rol presencial, de noche y con poca luz, que miran el
teléfono entre tiradas; cualquier grupo, nuevos y veteranos. Task: saber y cambiar PG, recursos,
ranuras y tirar ataques en segundos. Constraints: Material 3, tokens de AppTokens, AA verificado,
texto a 1.3x sin truncar lo crítico, contenido de paquetes denso (55-65 rasgos por clase).
Memorable moment: el set de dados de resina del personaje vive en su pantalla.

## Direction contract

THESIS: La pantalla de combate es la mesa de tu personaje con tu set de dados de resina: el color
trabaja (daño, curación, magia, turno) sobre una noche violeta. Rechaza la piel de obsidiana,
brasa y pergamino con borde rúnico en todo, y la hoja gris de app de banco.

OWN-WORLD: Fondo noche violeta casi negra, tarjetas en violeta tinta tonal sin contorno dorado.
Primario violeta nebulosa luminoso con texto oscuro; oro purpurina para lo que ven todos o el
turno; rosa sangre de dragón para daño, verde abismo para curación, azul hielo para magia.
Nombres en Cinzel; todo lo operativo en Atkinson Hyperlegible Next con cifras tabulares.

STORY: El jugador ve sus PG antes que nada, resta daño o suma curación con botones que dicen lo
que hacen, ve ranuras y usos de un vistazo, y tira con su dado de resina.

FIRST VIEWPORT: Barra superior con nombre en Cinzel y "Guerrero 3 · Humano". Banda de vida: "20 / 28"
grande, "+3 temp" en la misma línea, barra de PG rellena de resina a todo el ancho, fila
[− Daño] [cantidad] [+ Curar] etiquetada. Debajo, estados; luego pestañas Acciones · Conjuros ·
Recursos · Estado; tarjetas con un único botón relleno ("Tirar ataque"). Abajo a la derecha, el
botón de dados como dado de resina, sin anillo negro.

FORM: Material 3 de la plataforma con el mundo en tipo, paleta, densidad y un gesto: el relleno
de resina (remolino del set y destellos de purpurina) solo en barra de PG, botón de dados, aro del
avatar y logo; un 20 natural destella una vez. Grounded #2 (pick elegido por el usuario sobre el
asignado #7); seed:bfa2792a3b2e51cd.

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
