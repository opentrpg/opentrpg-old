# ADR 0004 — Permissions: campaign items and DM approval

**Status**: accepted (assumption validated; extended on 2026-10-06).

## Context

The user defined that a character's items belong to the campaign, that the player only modifies
them through operations (purchases and the like) and that the DM always approves modifications.

## Decision

- `CharacterItem` references the campaign; homebrew items (`ItemTemplate` with `campaignId`)
  live in the campaign.
- Operations allowed to the player without approval: buying/selling at an open shop, equipping,
  using a consumable, attunement, and combat auto-tracking (HP, slots, resources, conditions,
  concentration, rests).
- Any other modification of the character creates a `ChangeRequest` that the DM approves or
  rejects. DM and Owner apply changes directly: **within their campaign the DM role goes through
  no approval at all** (sheet, inventory, gold, custom items, rests and damage to any character
  in the party).
- A player only sees the sheet of their own characters; for the others only name, class and
  level. The DM sees all of them.

## Assumption

Combat auto-tracking does not require approval because it is keeping count, not changing the
sheet. If the user wants approval there too, those types are added to `ChangeRequest`.
