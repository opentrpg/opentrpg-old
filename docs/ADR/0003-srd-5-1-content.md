# ADR 0003 — Base content: SRD 5.1 (2014 rules)

**Status**: accepted.

## Context

A catalogue of races, classes, spells and items is needed. The 2014 rules are the most widely
used and have structured datasets; the SRD 5.1 is under CC-BY 4.0.

## Decision

Take the SRD 5.1 from the JSON dataset of the `5e-database` project (MIT licence, CC-BY 4.0
content) kept in `server/src/Systems/Dnd5e/seed/srd/`. `server/tools/SrdPack` turns it into the
D&D 5e base pack (`seed/srd-5.1.pack.json`), embedded in the module. Rules texts and content names
stay in English as the SRD gives them; the UI translates system terms through a glossary
([ADR 0013](0013-spanish-glossary.md)).

No document ships with the installation and no material copyrighted by Wizards of the Coast is
included. The administrator of each instance uploads PDFs to the library like any other document;
the SRD 5.1 PDF is CC-BY 4.0 and may be uploaded.

## Consequences

- CC-BY attribution is visible in the app and in the README.
- Content beyond the SRD arrives only through private content packs
  ([ADR 0007](0007-private-content-packs.md)).
