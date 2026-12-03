# App test notes

Knowledge kept from the comments of the app tests in `app/test/`.

## Layout and hosts

- Adaptive layout: bottom bar on phones (400 dp), rail from 840 dp (900), and from 1200 dp (1400) list and detail side by side in the campaign views. The sheet opens beside the list without leaving the view; the identity stays in the header, not beside the portrait.
- The host `opentrpg` registers the systems and keeps the assets and fonts the packages load under the same keys. The picture is drawn (not the placeholder), and the fallback Material icon is not.
- "Combat and map": the map table opens straight on the map it showed last.
- The dice button sits in its dock under the sub-tabs of "Detail" (it only floats over them on a short screen): every list ends with the sheet padding, above the button.
- Campaign title fit: tests load the bundled faces instead of the square test font so Cinzel widths are real; the role and the "Live" seal share the line under the name, and the title never runs under the actions. Use a 35-character name as the long case.

## Architecture test

Layers: the host `opentrpg` (`lib/`) only boots the app and registers the systems; the core `opentrpg_core` never reaches the D&D 5e module `opentrpg_dnd5e`; no package reaches into another with a relative path leaving its own `lib/`. Requirements (ADR 0010): the system contract and its widgets live in the core and only import Flutter and the core; no rule or system name leaks in. The 5e module uses them instead of its own copies.

## Reserved Gold Rule

On the main screens, every element painted in the gold (`AppTokens.oldGold` or its text variant, also through the badge theme) sits under a `ReservedGold` marker (`GoldReason.pending`: it awaits your decision, or `GoldReason.turn`: it is your turn). The check must find the golden elements it expects, so it never passes vacuously. Combat first (no decision waits there), then the session cards (the unread message waits for the player).

## Theme and assets

- Contrast uses WCAG 2.x relative luminance. "Nebula" is graphite with a hint of violet and a lavender accent; light is almost white paper, ink text.
- Variable fonts carry the weight as a variation; every selectable bundled family is declared; TrueType files start with the TrueType signature.
- The Android launcher layers are rasterized from `app/assets/brand/launcher/`. A bad rasterization gives the browser's "broken image" glyph (an all-transparent square), so the test checks every layer holds the d20: the background fills the layer, the die covers a good part of the 66 dp safe zone with its centre drawn, the monochrome layer is the outline of the die and its "T", the legacy icon is the full tile.

## Motion

`MotionScope(reduced: ...)` combines the setting and the system. Tests of looping animations (live seal, rage flames, level-up seal) use the `helpers/motion.dart` builder that reduces motion so `pumpAndSettle` does not wait forever; tests of the animations themselves pump without it. Embers keep moving while active, but not under reduced motion. `helpers/motion_pump.dart` holds the pump, painter and transform readers.

## Feature names and glossary

Seed features come from the SRD of this repository. A trailing use count is dropped ("Action Surge (1 use)" -> "Action Surge"). An option of its own and a feature the glossary does not know keep their name. In Spanish a known feature reads "Segundo aliento" with the original "Second Wind" after it; in English (the test locale) the fighter's panel and the Traits tab both show the SRD name with no original suffix, and an unknown feature shows as it is.

## Retraining

Unchanged choices leave nothing to save; the same improvement split differently is also unchanged. A feat that is ineligible says why; the other asks for its ability.

## Helpers

- `ArrowText` shows its arrows as icons, so `find.text` does not see them.
- `FakeCatalogRepository` (split into `catalog_fake_base`, `catalog_reference_fake`, `catalog_creature_fake`) filters and pages spells and items like the server. Missing details fail like a 404; list endpoints answer summaries; rules lists come without body. `enabledPacks` maps each campaign to its enabled packs: lists keep base content (`srd` or no source), homebrew and those packs; campaigns not in the map see everything. `campaignCalls` records the `campaignId` of every list call (null is the global catalog), `spellTagCalls` the `tag`, `itemGroupCalls` the group filter, with `itemGroupOf` giving each item's group.
- `FakeContentPackRepository` imports by adding or replacing the pack named after the file and records the call. Its 400 errors are ProblemDetails with `errors` as "path: message" strings. The content-pack API fake takes `packs` (system packs, base included) and `enabled` per campaign; share the `enabled` map with `FakeCatalogRepository.enabledPacks` so a campaign's catalog follows what is saved.
- `FakeEncounterRepository` applies the server's creature rules: damage takes temporary hit points first and stops at 0, healing stops at the maximum, temporary hit points keep the higher value. `makeCreatureCombatant` is a 7/7 HP goblin by default; `makeCharacterCombatant` is a player's ally, an NPC of the DM when `ownerUserId` is null.
