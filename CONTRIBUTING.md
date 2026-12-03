# Contributing to OpenTRPG

Project rules (privacy, structure, code, product, UI, testing) are in
[docs/guidelines.md](docs/guidelines.md). This document fixes how a change reaches `master`.

## Flow: issue, branch, pull request, fast-forward

1. **Issue first.** Every change starts with an issue that says what happens and what is wanted.
2. **Branch `change/<name>`** from `master`, short English kebab-case name
   (`change/initiative-dock`). Nothing is committed directly on `master`.
3. **Pull request** from that branch to `master`:
   - the title reads like a commit subject (English, imperative);
   - the body follows the template (`.github/pull_request_template.md`) and says `Closes #<issue>`.
4. **Fast-forward to `master`.** With the pull request checks green, `master` moves to the same
   commits as the branch (`git push origin change/<name>:master`, never `--force`). GitHub's merge
   button is never used (no merge, squash or rebase), so the reviewed commits are the ones that
   land, with the same hashes. If `master` moved, rebase the branch and let the checks run again.

## Commits

- English, imperative subject that says what the change does (`Dock the initiative window to the
  side`), optional body with the why. No type prefixes are required.
- **One commit per finished thing**: it builds, passes its tests and can be explained on its own.
- No assistant attribution lines, "generated with" notes, model names or session links, and no
  personal data (local paths, user or machine names, emails, real domains or IPs).

## Versions and releases

- The version is the `VERSION` file at the root, SemVer `MAJOR.MINOR.PATCH`, changed by hand in
  the change that warrants it: MAJOR for breaking changes, MINOR for new features, PATCH for
  fixes ([ADR 0015](docs/ADR/0015-hand-maintained-semver.md)). Commit subjects do not affect it.
- `bash scripts/version.sh check` keeps the host pubspecs equal to `VERSION`; update them in the
  same change (`scripts/version.sh name` and `code` print the values).
- A release is a tag `v<VERSION>` on `master`. The release workflow refuses a tag that differs
  from `VERSION` and publishes the APK, the desktop AppImage, Flatpak bundle and tarball, the
  content pack validator and schema, and the server image. Pushes to `master` never publish
  anything.

## Continuous integration

- Pull requests: full validation (code rules, server tests, app and desktop analysis and tests,
  every build).
- Pushes to `master`: builds only (server, debug APK, desktop bundle and Flatpak bundle, image).

## Pull requests that fix something

The body of a fix argues four points:

1. **Why it is a defect**: what it does today and what it should do.
2. **Why it is not a new feature**: which promised behaviour comes back.
3. **Who it affects**: DM, player, administrator; on which screen or in which situation.
4. **What improves, verifiably**: the test that covers it or the steps to see it.
