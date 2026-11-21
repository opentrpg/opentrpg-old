# Fase 38 — Condiciones, requisitos y disparadores visibles (genérico para cualquier sistema)

Contrato de la fase. Viene de medir la estructura de paquetes de contenido reales, contando solo
claves y formas, sin leer textos. Los paquetes no están versionados y nada de su contenido entra
en el repo.

## Lo medido

| | Suplemento grande de terceros | Paquete pequeño |
|---|---|---|
| Bloques de requisito o condición estructurados | 273 | 19 |
| Campos que usan | nivel mínimo (192), opciones previas (102), subclase (87), raza (18), truco conocido (15), rasgo de clase (11), características (≈25), pacto (6), lanzamiento de conjuros, competencia, tamaño | nivel mínimo, competencia, características, lanzamiento de conjuros |
| Alternativas (`anyOf`) | 8 | 0 |
| Recursos con usos y recarga | 205 (15 con dados, 6 que escalan con el nivel) | 24 |
| Fórmulas | 50, sobre `mod:<car>` (las seis), `classLevel`, `halfClassLevel`, `characterLevel`, `proficiencyBonus` | 4 |
| Modificadores de hoja | 94 de 18 tipos (CA por fórmula, rango de crítico, velocidad, ataque, daño, máximos de característica, recuperación de dados de golpe, salvaciones de muerte, máximo de recursos…) | 2 |
| Hechizos con alguna condición estructurada | **0 de 138** | 0 de 42 |
| Hechizos de concentración | 46 (codificada **en el texto de la duración**) | 28 (campo booleano) |

Conclusiones:

1. Hay dos clases de condición:
   - **Evaluables**: estructuradas. El servidor puede decir si se cumplen.
   - **Narrativas**: solo en prosa. Las condiciones raras de activación de hechizos y rasgos viven
     ahí. Nadie puede evaluarlas automáticamente; las decide la mesa.
2. El mismo hecho llega codificado de formas distintas según el paquete (concentración como
   booleano o dentro de la duración). La normalización es trabajo del servidor del sistema, nunca
   de la UI.
3. Nada de esto es exclusivo de D&D 5e ni de un suplemento. El contrato se define en el núcleo y
   cada sistema lo rellena.

## Contrato del núcleo (servidor `OpenTrpg.Core.*` y `opentrpg_core`)

Todo elemento que la UI muestra en una tarjeta (rasgo, dote, opción, hechizo, objeto, acción) puede
llevar en su DTO, además de lo que ya tiene:

- `requirements: Requirement[]`, cada uno con:
  - `label`: texto corto en español, por ejemplo "Nivel 5", "Fuerza 13 o Destreza 13",
    "Conocer «Prestidigitación»".
  - `state`: `met`, `unmet`, `judged` (narrativo, lo decide el DM o la mesa) o `unknown` (sin datos
    o sin red).
  - `reason`: opcional, solo con `unmet`, por ejemplo "Tienes 3".
  - `source`: opcional; el origen ("Paquete X · Subclase Y"), siguiendo la regla de que cada valor
    se explica.
- `trigger: string?`: el disparador en una línea ("Cuando una criatura que ves te impacta"), con un
  máximo de 160 caracteres.
- `uses: { current, max, recharge, maxBreakdown }?`: el máximo calculado lleva su desglose (por
  ejemplo, `mod:cha` + `halfClassLevel` → "CAR +3, mitad de nivel +2").

Cada sistema implementa la evaluación en su módulo (`IGameSystem`). D&D 5e traduce `prerequisites`,
`minLevel`, `anyOf`, `requiresOptions`, `subclasses`, `races` y `classFeature` a `requirements`, y
`prerequisitesText` a `judged`. Otro sistema usa sus propias reglas y la UI no cambia.

## Esquema de paquetes (compatible hacia atrás; `docs/content-packs.md` y ADR nuevo)

- Campo opcional `trigger` (≤ 160) en hechizos, rasgos, dotes y opciones: el autor del paquete
  resume el disparador. Sin él, no se muestra línea de disparador y la condición queda en la
  descripción (sigue siendo `judged` si es un requisito).
- La concentración y el ritual se normalizan en el servidor (booleano o deducidos de la duración y
  del tiempo de lanzamiento). La UI recibe siempre `concentration: bool` y `ritual: bool`.

## UI (componentes en `opentrpg_core`, usados por `opentrpg_dnd5e`)

- `RequirementChips` en cada tarjeta, con los tres estados distinguibles **también sin color**:
  - cumple: marca y `mossText`;
  - no cumple: "Falta: Nivel 5 (tienes 3)" en `bloodText`;
  - narrativo: "Lo decide el DM" en `arcaneText`.
- La línea "Se activa: …" (`trigger`) bajo el título, recortada a una línea.
- Lo que no cumple **no se esconde**: aparece atenuado, con el motivo y sin botón de usar.
- Filtro "Disponibles ahora" en listas largas (rasgos, opciones, hechizos), junto al buscador.
- Las tarjetas siguen el §7 de la fase 37: la descripción se recorta a 3 líneas con "Ver más", y
  los requisitos y el disparador nunca se recortan.
- Sin red, `unknown` se muestra como "Sin datos" y nunca como "no cumple".

## Pruebas

- Servidor: cada tipo de requisito del sistema 5e produce el `state` correcto. Un `anyOf` se
  cumple con cualquiera de sus alternativas. `prerequisitesText` produce `judged`. La concentración
  se normaliza en los dos formatos. Paquetes de prueba ficticios.
- App: chips en los cuatro estados (también con la escala de letra a 1.3×), los no cumplidos
  visibles y deshabilitados, y el filtro "Disponibles ahora".
- Un test de arquitectura comprueba que `opentrpg_core` no importa nada de 5e para estos
  componentes.
