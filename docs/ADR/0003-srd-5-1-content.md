# ADR 0003 — Base content: SRD 5.1 (2014 rules)

**Status**: accepted.

## Context

A catalogue of races, classes, spells and items is needed. The 2014 rules are the most widely
used and have structured datasets; the SRD 5.1 is under CC-BY 4.0.

## Decision

Import the SRD 5.1 from the JSON dataset of the `5e-database` project (MIT licence, CC-BY 4.0
content) included in `server/seed/srd/`. The content is kept in English; the UI is in Spanish and
the DM can rename items or spells in their campaign.

The SRD 5.1 PDF (CC-BY 4.0) is bundled as a system document of the library. No Wizards of the
Coast copyrighted material (Player's Handbook, DMG, etc.) is included; the administrator of each
instance can upload their own PDFs.

## Consequences

- CC-BY attribution is visible in the app and in the README.
- If the project later migrates to SRD 5.2 (2024 rules), the catalogue is versioned by `ruleset`.
