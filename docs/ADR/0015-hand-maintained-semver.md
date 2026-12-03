# ADR 0015 — Hand-maintained semantic version

**Status**: accepted (2026-12-03).

## Context

Deriving the version from commit types makes every commit subject a release decision and requires
the full git history in CI to compute it.

## Decision

- A `VERSION` file at the repository root holds the version, SemVer `MAJOR.MINOR.PATCH`. It is
  changed by hand, in the change that warrants it.
- The server build, both Flutter hosts and the Docker image read it. `scripts/version.sh check`
  keeps the host `pubspec.yaml` files equal to it and derives the build number as
  `MAJOR*1000000 + MINOR*1000 + PATCH`.
- Releases are built only from a `v*` tag equal to `v` + the content of `VERSION`, by
  `.github/workflows/release.yml`. It publishes a GitHub release with the APK, the desktop
  AppImage, Flatpak bundle and tar.gz, the content pack validator (Linux and Windows) and
  `content-pack.schema.json`, and pushes the server image to GHCR. Pushes to `master` publish
  nothing.
- Commit subjects do not affect the version.

## Consequences

- Explicit control over what is a release and which number it gets.
- Simpler CI: no git history is needed to compute a version.
- Someone has to remember to bump `VERSION` and to tag.
- The `pubspec.yaml` copies are checked by `scripts/version.sh check`, not read from `VERSION`.
