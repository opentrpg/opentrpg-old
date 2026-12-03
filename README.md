<div align="center">

<img src="app/assets/brand/opentrpg-mark.svg" alt="" width="112">

# OpenTRPG

**The companion app for your in-person tabletop game.**<br>
Each player carries their character on their phone; the DM runs the game from a PC and shows maps and images on a TV or projector.

[![Latest release](https://img.shields.io/github/v/release/opentrpg/opentrpg?label=release&color=6B33C9)](https://github.com/opentrpg/opentrpg/releases/latest)
[![CI](https://github.com/opentrpg/opentrpg/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/opentrpg/opentrpg/actions/workflows/ci.yml)
![Android](https://img.shields.io/badge/Android-APK-3DDC84?logo=android&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-AppImage-FCC624?logo=linux&logoColor=black)
![Self-hosted](https://img.shields.io/badge/self--hosted-Docker-2496ED?logo=docker&logoColor=white)

</div>

---

OpenTRPG is not a virtual tabletop or an online game: **it accompanies a physical table**. Sheets
calculate themselves, combat is tracked live and the DM decides what is revealed and what is
approved. It is open source, runs on your own server and is built for several game systems; today
it ships **D&D 5e** (SRD 5.1). The app speaks English and Spanish (device language).

## Download

Every release publishes everything in [**Releases**](https://github.com/opentrpg/opentrpg/releases/latest):

| For | File |
|-----|------|
| Players (Android) | `opentrpg-<version>.apk` |
| DM on Linux | `opentrpg-desktop-<version>-x86_64.AppImage`, the `.flatpak` bundle or the `.tar.gz` |
| Server | Docker image `ghcr.io/opentrpg/opentrpg-api` |

The first time you open the app, enter your group's server address.

## Run your server

ASP.NET Core with PostgreSQL, started with Docker Compose; the reverse proxy and email (SMTP) are
up to the operator. Full guide: [deploy/README.md](deploy/README.md).

```bash
cd deploy
cp .env.sample .env
docker compose pull && docker compose up -d
```

The first time, open `https://<your PUBLIC_URL>/admin` to create the administrator account.

## Development

| Folder | Contents |
|--------|----------|
| `server/` | .NET 10 solution: core in `src/Core`, D&D 5e module in `src/Systems/Dnd5e`, tests |
| `app/` | Flutter Android host, `packages/core` (generic core) and `packages/dnd5e` (D&D 5e module) |
| `desktop/` | Flutter Linux host for the DM, with the table view (TV or projector) in a second window |
| `deploy/` | Docker Compose with `api` and `postgres` |
| `docs/` | Guidelines, architecture decisions, content packs, export and import |

```bash
cd server && dotnet build && dotnet test
cd app && flutter pub get && flutter test
cd desktop && flutter run -d linux
```

Read [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/guidelines.md](docs/guidelines.md) before
changing anything; decisions are in [docs/ADR](docs/ADR).

## Licenses and attribution

The code is published under the MIT license ([LICENSE](LICENSE)). Rules content comes from the **System
Reference Document 5.1** by Wizards of the Coast, licensed under
[Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/legalcode). This
project is not affiliated with Wizards of the Coast and includes no copyrighted material outside
the SRD.
