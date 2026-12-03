# ADR 0007 — Private content packs per instance

**Status**: accepted.

## Context

The SRD 5.1 includes a single subclass per class and a fraction of the published options. Users
who own the official rulebooks want to use their content (subclasses, items, spells, races,
backgrounds), but that material is copyrighted by Wizards of the Coast and cannot enter this
public repository (ADR 0003, `docs/guidelines.md`).

## Decision

- The repository and the Docker image only contain the SRD 5.1 (CC-BY 4.0).
- The API accepts JSON **content packs** (`docs/content-packs.md`) that the administrator imports
  into their instance from the app (`/api/v1/admin/content-packs`). Each catalogue definition
  carries a `Source` column (`srd` or the pack id); re-importing a pack replaces its content and
  deleting it removes it without touching the SRD or the characters (which show "content not
  available").
- Packs are created outside the repository, from material the user owns, and are never
  committed (`content-packs/` in `.gitignore`). The example in the documentation is fictitious.

## Consequences

- Catalogue queries are multi-source; pack indexes carry the pack id as a prefix so they do not
  collide with the SRD.
- Database backups include the imported content.
