# Game system contract

A game system (D&D 5e first) is an `IGameSystem` registered per request scope with `AddGameSystem`, listed by `IGameSystemRegistry` (lookup is case-insensitive and trimmed; the default is the first registered; the core names no system, so callers pass the system id to `Campaign.Create`). `CampaignSystems` resolves the system of a campaign once per request: 404 if the campaign does not exist, 409 if its system is not registered.

The core calls the system through small interfaces: sheet (calculation with breakdowns, validated edits, core profile fields), creation (origins, activation checks and preparation), rest, item rules, change requests, choices that became invalid, combat, progression, party group actions and the content catalog (base pack loaded at startup; content packs validated and written inside a transaction the core opens). A character is handed to the system as `CharacterRef`: the core character plus the system part, loaded lazily once. Money is an integer in the minor unit of the system's currency; `ICurrencySystem.Noun` is the localized money noun core texts quote (5e: "gold"). `IChangeRequestSystem.TypeLabel` names the system's own change request types (null for unknown types).

## Requirements and card extras (phase 38, ADR 0010)

Every system fills `ElementConditions` for its cards: requirements, a one-line trigger (whitespace collapsed, cut with an ellipsis) and limited uses (what is left, the maximum with its breakdown, when they return). Requirement states are met, unmet (with a reason, only sent when unmet), judged (the DM decides) and unknown (never shown as unmet). The app shows the four without relying on color. A list is usable when nothing is unmet; its overall state is unmet, else unknown, else judged, else met (met when empty).

`JsonFields` converts system JSON objects to the `[JsonExtensionData]` dictionaries that core DTOs use to write system fields at their own level. `PartyLoader` loads the active characters of a campaign for a DM (403 for players, 404 for non-members); unknown ids give 404.
