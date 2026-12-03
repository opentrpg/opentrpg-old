# ADR 0008 — Semantic versioning with GitVersion

**Status**: superseded by ADR 0015.

> Superseded: versions are now maintained by hand, see [ADR 0015](0015-hand-maintained-semver.md).

## Context

CI releases all came out as `0.1.0` (with `-build.N`), because the version was fixed in
`app/pubspec.yaml` and the Docker image received none. There was no way to know what changed
between two versions, nor for the app and the API to report the same one.

## Decision

- Semantic version `MAJOR.MINOR.PATCH` computed by **GitVersion 6** (`GitVersion.yml`, workflow
  `GitHubFlow/v1`, `master` in `ContinuousDeployment` mode).
- The version comes from the type of the new commits since the last `vX.Y.Z` tag (Conventional
  Commits, `CONTRIBUTING.md`): `feat` bumps the minor, `fix` and `perf` the patch, `<type>!:` or a
  `BREAKING CHANGE:` footer the major, and the rest (`docs`, `ci`, `test`, `refactor`, `style`,
  `chore`, `build`, `revert`) does not bump. A push to `master` without a bump publishes no
  release, APK or image. CI creates the tag when it publishes the release, and it is the base of
  the next calculation. The `master` runs are queued.
- (Previously the patch was bumped on every push and `+semver: minor|major` bumped the minor or
  the major; replaced by the commit type when adopting Conventional Commits.)
- The same version goes to the APK (`versionName`), to the image (`:X.Y.Z` and
  `GET /api/v1/app/info`) and to the GitHub release. `versionCode` remains the CI run number.
- The manual `release.yml` workflow is removed; its optional publication to the server moves to CI.

## Consequences

- Nobody edits versions by hand; the old `v0.1.0-build.N` tags remain as history and the first
  managed version is `0.2.0` (`next-version`).
- CI needs the full history (`fetch-depth: 0`).
