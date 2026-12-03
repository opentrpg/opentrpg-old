# ADR 0001 — Mobile client in Flutter

**Status**: accepted.

## Context

The mobile target is Android. The server is .NET. Kotlin/Compose, .NET MAUI, a PWA and Flutter
were considered.

## Decision

Flutter. Good user experience, stable tooling, mature PDF viewer and local cache, and it leaves
an iOS version open without a rewrite.

## Consequences

- Two languages in the repo (C# and Dart). The API contracts are documented with OpenAPI and the
  Dart client is generated or written by hand from them.
- The APK is distributed directly (no Play Store) in the GitHub releases, which the app reads to
  offer updates.
