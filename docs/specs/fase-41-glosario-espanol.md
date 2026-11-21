# Fase 41 — Glosario en español para los términos del sistema

Contrato de la fase. Viene de la crítica (P1, "mezcla de idiomas y nombres duplicados"): la misma
pantalla dice "Human · Fighter 3" y "Guerrero (nivel 3)", y una tarjeta de ataque mezcla
"Longsword", "1d8+3 Slashing" y "Versatile" con "Acción" y "Tirar daño".

## Decisión (ADR nuevo, con el siguiente número libre)

Se refina la decisión fijada "Contenido SRD en inglés, UI en español":
- **Los términos del sistema que la interfaz muestra a menudo se muestran en español**, mediante
  un glosario cerrado indexado por el `index` del SRD.
- **Los textos de reglas** (descripciones de hechizos, rasgos, dotes, objetos, criaturas) y los
  **nombres propios de contenido** (hechizos, rasgos, dotes, objetos mágicos) siguen como vienen
  del SRD o del paquete.
- El original nunca se pierde: el detalle y la hoja de lectura lo muestran atenuado
  ("Espada larga · *Longsword*"), porque los jugadores lo buscan en sus libros.

Hay que actualizar la línea correspondiente de CLAUDE.md ("Decisiones fijadas") y enlazar el ADR.

## Alcance del glosario (`app/packages/dnd5e/lib/i18n/glossary.dart`, o donde viva hoy `l10n`)

| Grupo | Ejemplos |
|---|---|
| Clases (12) y subclases del SRD | ya existe `classThemes[].labelEs`: muévelo o reutilízalo |
| Razas y subrazas del SRD | Human → Humano, Hill Dwarf → Enano de las colinas |
| Tipos de daño (13) | Slashing → cortante, Fire → fuego |
| Propiedades de arma | Versatile → versátil, Finesse → sutil, Two-Handed → a dos manos |
| Categorías de arma y armadura | Martial Melee → cuerpo a cuerpo marcial |
| Armas y armaduras **mundanas** del SRD | Longsword → espada larga, Chain Mail → cota de malla |
| Condiciones (15) | Poisoned → envenenado |
| Escuelas de magia (8) | Evocation → evocación |
| Tamaños y tipos de criatura | Medium → mediano, Fiend → infernal |
| Idiomas estándar y exóticos del SRD | Common → común |

- Las traducciones son las de uso habitual en la comunidad hispanohablante. Ninguna se copia de
  textos con copyright: son términos sueltos de vocabulario.
- Concordancia: el glosario guarda el término en minúscula y con su género cuando hace falta
  ("1d8 + 3 cortante", "Concentración", "Envenenado" con mayúscula al inicio de etiqueta).
- **Paquetes de contenido:** campo opcional `localizedNames: { "es": "…" }` en clases, subclases,
  razas, objetos y condiciones (documentado en `docs/content-packs.md`; el importador lo valida
  con ≤ 100 caracteres y lo expone en el catálogo). Sin él, se muestra el nombre del paquete tal
  cual.
- Un índice sin traducción muestra el nombre original: nunca un hueco ni la clave.

## Dónde se aplica

- Cabecera del personaje y lista de personajes ("Guerrero 3 · Humano"), roster del DM.
- Tarjetas de ataque ("Espada larga", "1d8 + 3 cortante", "Versátil (1d10 + 3)").
- Condiciones y concentración en la banda de vida y en el roster.
- Inventario y tiendas (nombres de armas y armaduras mundanas y sus propiedades).
- Compendio: el título va en español si hay glosario y el original atenuado debajo; la búsqueda
  encuentra por los dos nombres.
- Asistente de creación y subida de nivel: clases, razas e idiomas.

## Pruebas

- Cobertura: cada `index` SRD de los grupos de arriba tiene traducción (el test lee el seed del
  SRD del repo: `server/.../seed/srd`).
- Sin huecos: un índice desconocido devuelve el original.
- `localizedNames.es` de un paquete ficticio sustituye al nombre.
- Las pantallas del combate y la cabecera ya no muestran "Fighter", "Human", "Longsword",
  "Slashing" ni "Versatile" con el SRD de prueba.
- La búsqueda del compendio encuentra "espada larga" y "longsword".
- `flutter analyze` y `flutter test` en verde (salvo el test de sesiones que ya fallaba); en el
  servidor, `dotnet test` si se toca el importador.
