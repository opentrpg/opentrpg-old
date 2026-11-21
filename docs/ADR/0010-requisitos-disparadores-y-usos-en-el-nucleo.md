# ADR 0010 — Requisitos, disparadores y usos como contrato del núcleo

**Estado**: aceptado (2026-11-21). Fase 38 (`docs/specs/fase-38-condiciones-y-requisitos.md`).

## Contexto

Medida la estructura de paquetes de contenido reales (solo claves y formas, sin leer textos), un
suplemento grande trae cientos de requisitos estructurados (nivel mínimo, opciones previas, subclase,
raza, características, alternativas) y cientos de recursos con recarga, mientras que las condiciones
de activación de los hechizos solo están en prosa. Además, el mismo hecho llega codificado de formas
distintas: la concentración es un booleano en un paquete y solo una frase de la duración
("Concentration, up to 1 minute") en otro.

Hasta ahora el asistente de subida de nivel juntaba los motivos en una sola frase (`reason`) y el
resto de pantallas no mostraba requisitos. Nada de esto es exclusivo de D&D 5e ni de un suplemento.

## Decisión

1. **Contrato en el núcleo.** `OpenTrpg.Core.Application.Requirements` define `RequirementDto`
   (`label`, `state`, `reason?`, `source?`), los estados `met`, `unmet`, `judged` y `unknown`,
   `ElementUsesDto` (`current`, `max`, `recharge`, `maxBreakdown`) y la interfaz `IConditionedElement`
   (`requirements`, `trigger`, `uses`) que implementa cada DTO de tarjeta. `ElementConditions`
   normaliza el disparador a una línea de 160 caracteres como máximo y calcula si algo está
   disponible (ningún requisito `unmet`; `judged` y `unknown` no bloquean). En la app, el mismo
   contrato vive en `opentrpg_core` (`core/requirements/requirement.dart`) con sus componentes
   (`RequirementChips`, `TriggerLine`, `ElementUsesLine`, `AvailableNowFilter`, `ConditionedEntry`).
   Un test de arquitectura en cada lado comprueba que el núcleo no conoce ningún sistema.
2. **Cada sistema evalúa sus reglas en su módulo.** D&D 5e (`Dnd5eRequirements`,
   `PrerequisiteEvaluator.Checks`) traduce cada campo de `prerequisites` (`minLevel`,
   `characterLevel`, características, `anyOf`, `options`, `subclasses`, `races`, `sizes`,
   `proficiency`, `spellcasting`, `classFeature`/`classes`, `spellcastingAbilityMin`, `pactBoon`,
   `cantrip`) a un requisito con su estado y lo que tiene el personaje ("Tienes 3"). Un `anyOf` es
   un solo requisito ("Fuerza 13 o Destreza 13") que se cumple con cualquiera de sus alternativas.
3. **Lo narrativo lo decide la mesa.** `prerequisitesText` produce un requisito `judged` ("Lo decide
   el DM") cuando es la única condición. Si una opción, dote o subclase trae también requisitos
   estructurados, el texto es la versión literal de esos campos y no se repite; en los niveles
   auxiliares el texto se suma a los estructurados. Lo `judged` nunca vuelve no elegible una opción.
4. **Normalizar es trabajo del servidor.** La concentración y el ritual llegan siempre como booleanos:
   el importador y la lectura (`SpellDefinition.IsConcentration` / `IsRitual`) los deducen también
   de una duración que empieza por "Concentration" y de un tiempo de lanzamiento que dice "ritual",
   y los filtros `?concentration=` y `?ritual=` del catálogo usan la misma regla.
5. **Campo `trigger` opcional en los paquetes** (hechizos, rasgos, dotes y opciones; una línea, ≤ 160),
   compatible hacia atrás: sin él no hay línea "Se activa: …" y la condición queda en la descripción.
   Columnas `Trigger` en `CatalogSpells`, `CatalogFeatures` y `CatalogOptions` (migración
   `AddElementTriggers`).
6. **Dónde llega.** Opciones del plan de subida (`requirements`, `trigger`), dotes del personaje
   (`requirements` contra la hoja actual, `trigger`, `uses`), rasgos del personaje (`features`: todos
   los de sus clases y subclases, también los de niveles aún no alcanzados con "Nivel N de Clase" sin
   cumplir, y los usos del recurso que conceden), conjuros del personaje (`concentration`, `ritual`,
   `trigger` y "Preparado" en las clases que preparan) y conjuros y rasgos del catálogo (`trigger`).
   Los rasgos del personaje no repiten la descripción: la app ya la tiene del detalle de la clase.

## Consecuencias

- Lo que no se cumple no se esconde: se atenúa, dice qué falta y no ofrece botón de uso. El filtro
  "Disponibles ahora" de las listas largas quita lo que tiene algún requisito `unmet`.
- Los cuatro estados se distinguen sin color (marca, "Falta: …", "Lo decide el DM", "Sin datos") y
  `unknown` nunca se muestra como no cumplido.
- Un segundo sistema rellena los mismos DTO con sus reglas y la UI no cambia.
- La respuesta del personaje crece con la lista `features` (sin descripciones). Si un paquete trae
  muchas más clases por personaje, se puede pasar a una ruta propia sin cambiar el contrato.
- Los requisitos de los hechizos siguen siendo casi siempre narrativos: ningún paquete medido los
  estructura. Si alguno lo hace, entrarán por el mismo contrato.
