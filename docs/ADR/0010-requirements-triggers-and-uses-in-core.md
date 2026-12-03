# ADR 0010 — Requirements, triggers and uses as a core contract

**Status**: accepted (2026-11-21).

## Context

Having measured the structure of real content packs (only keys and shapes, without reading texts),
a large supplement brings hundreds of structured requirements (minimum level, prior options,
subclass, race, abilities, alternatives) and hundreds of resources with recharge, while the
activation conditions of spells exist only in prose. Moreover, the same fact arrives encoded in
different ways: concentration is a boolean in one pack and only a phrase of the duration
("Concentration, up to 1 minute") in another.

Until now the level-up wizard gathered the reasons into a single sentence (`reason`) and the other
screens did not show requirements. None of this is exclusive to D&D 5e or to a supplement.

## Decision

1. **Contract in the core.** `OpenTrpg.Core.Application.Requirements` defines `RequirementDto`
   (`label`, `state`, `reason?`, `source?`), the states `met`, `unmet`, `judged` and `unknown`,
   `ElementUsesDto` (`current`, `max`, `recharge`, `maxBreakdown`) and the interface
   `IConditionedElement` (`requirements`, `trigger`, `uses`) implemented by every card DTO.
   `ElementConditions` normalises the trigger to a line of at most 160 characters and computes
   whether something is available (no `unmet` requirement; `judged` and `unknown` do not block).
   In the app, the same contract lives in `opentrpg_core`
   (`core/requirements/requirement.dart`) with its components (`RequirementChips`, `TriggerLine`,
   `ElementUsesLine`, `AvailableNowFilter`, `ConditionedEntry`). An architecture test on each side
   checks that the core knows no system.
2. **Each system evaluates its rules in its module.** D&D 5e (`Dnd5eRequirements`,
   `PrerequisiteEvaluator.Checks`) translates each field of `prerequisites` (`minLevel`,
   `characterLevel`, abilities, `anyOf`, `options`, `subclasses`, `races`, `sizes`,
   `proficiency`, `spellcasting`, `classFeature`/`classes`, `spellcastingAbilityMin`, `pactBoon`,
   `cantrip`) into a requirement with its state and what the character has ("Tienes 3"). An
   `anyOf` is a single requirement ("Fuerza 13 o Destreza 13") met by any of its alternatives.
3. **The narrative is decided by the table.** `prerequisitesText` produces a `judged` requirement
   ("Lo decide el DM") when it is the only condition. If an option, feat or subclass also brings
   structured requirements, the text is the literal version of those fields and is not repeated;
   in the auxiliary levels the text is added to the structured ones. Something `judged` never makes
   an option ineligible.
4. **Normalising is the server's job.** Concentration and ritual always arrive as booleans: the
   importer and the read path (`SpellDefinition.IsConcentration` / `IsRitual`) also deduce them
   from a duration that starts with "Concentration" and from a casting time that says "ritual", and
   the catalogue filters `?concentration=` and `?ritual=` use the same rule.
5. **Optional `trigger` field in packs** (spells, features, feats and options; one line, ≤ 160),
   backwards compatible: without it there is no "Se activa: …" line and the condition stays in the
   description. `Trigger` columns in `CatalogSpells`, `CatalogFeatures` and `CatalogOptions`
   (migration `AddElementTriggers`).
6. **Where it shows up.** Level-up plan options (`requirements`, `trigger`), character feats
   (`requirements` against the current sheet, `trigger`, `uses`), character features (`features`:
   all of those of their classes and subclasses, including those of levels not yet reached with an
   unmet "Nivel N de Clase", and the uses of the resource they grant), character spells
   (`concentration`, `ritual`, `trigger` and "Preparado" in the classes that prepare) and catalogue
   spells and features (`trigger`). Character features do not repeat the description: the app
   already has it from the class detail.

## Consequences

- What is not met is not hidden: it is dimmed, says what is missing and offers no use button. The
  "Disponibles ahora" filter of long lists removes whatever has some `unmet` requirement.
- The four states are told apart without colour (mark, "Falta: …", "Lo decide el DM", "Sin datos")
  and `unknown` is never shown as unmet.
- A second system fills the same DTOs with its rules and the UI does not change.
- The character response grows with the `features` list (without descriptions). If a pack brings
  many more classes per character, it can move to its own route without changing the contract.
- Spell requirements remain almost always narrative: no measured pack structures them. If one
  does, they will enter through the same contract.
