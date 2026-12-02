<div align="center">

<img src="app/assets/brand/opentrpg-mark.svg" alt="" width="112">

# OpenTRPG

**La app compañera para tu mesa de rol presencial.**<br>
Cada jugador lleva su personaje en el teléfono; el DM dirige desde la PC y muestra mapas e imágenes en la TV o el proyector.

[![Última versión](https://img.shields.io/github/v/release/opentrpg/opentrpg?label=versi%C3%B3n&color=6B33C9)](https://github.com/opentrpg/opentrpg/releases/latest)
[![CI](https://github.com/opentrpg/opentrpg/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/opentrpg/opentrpg/actions/workflows/ci.yml)
![Android](https://img.shields.io/badge/Android-APK-3DDC84?logo=android&logoColor=white)
![Linux](https://img.shields.io/badge/Linux-AppImage-FCC624?logo=linux&logoColor=black)
![Autohospedada](https://img.shields.io/badge/autohospedada-Docker-2496ED?logo=docker&logoColor=white)

[Descargar](#descargar) · [Qué hace](#qué-hace) · [Montar tu servidor](#montar-tu-servidor) · [Desarrollo](#desarrollo)

</div>

---

OpenTRPG no es un tablero virtual ni un juego en línea: **acompaña una mesa física**. Las hojas se
calculan solas, el combate se sigue en vivo y el DM decide qué se revela y qué se aprueba. Es de
código abierto, la instalás en tu propio servidor y está pensada para varios sistemas de juego; hoy
trae **D&D 5e** (SRD 5.1).

## Descargar

Cada versión publica todo en [**Releases**](https://github.com/opentrpg/opentrpg/releases/latest):

| Para | Archivo |
|------|---------|
| Jugadores (Android) | `opentrpg-<versión>.apk` |
| DM en Linux | `opentrpg-desktop-<versión>-x86_64.AppImage` (o el `.tar.gz`) |
| Servidor | imagen Docker `ghcr.io/opentrpg/opentrpg-api` |

La primera vez que abrís la app, le indicás la dirección del servidor de tu grupo.

## Qué hace

### Para los jugadores

- **Hoja semiautomática**: características, competencias, CA, ataques y conjuros se calculan
  solos, y cada bonificación muestra de dónde sale.
- **Combate en la mano**: vida, condiciones, concentración, espacios de conjuro, recursos de clase
  y tiradas con un toque, con críticos y desglose de dados.
- **Creación y subida de nivel guiadas**, con mejoras y dotes que se pueden cambiar después (con
  el visto bueno del DM).
- **Inventario, dinero y alijo del grupo**, tiendas del DM y mensajes secretos.
- **Sin conexión, en modo lectura**: la hoja sigue a mano aunque se caiga la red.

### Para el DM

- **Mesa del DM** en la PC: iniciativa, personajes, documentos PDF y PNJ rápidos en ventanas
  flotantes o fijadas al costado.
- **Avisos en vivo** de las tiradas, las habilidades y la vida que les queda a los personajes.
- **Aprobaciones**: los cambios de los jugadores a sus hojas pasan por el DM.
- **Campaña completa**: lore, mapas con puntos y niebla de guerra, sesiones con recordatorios,
  tiendas y descansos del grupo.
- **Paquetes de contenido**: sumá clases, dotes y objetos propios a cada campaña.

### Para la mesa

- **TV o proyector** en una segunda ventana: el DM lleva el mapa con su niebla, o una imagen
  (un retrato, un objeto, un edificio), y los jugadores ven solo lo que él decide.

## Montar tu servidor

El servidor es ASP.NET Core con PostgreSQL y se levanta con Docker Compose. El proxy inverso y el
correo (SMTP) quedan a cargo de quien lo opera.

```bash
cd deploy
cp .env.sample .env                  # completá los valores (imagen, base, PUBLIC_URL, SMTP...)
docker compose pull && docker compose up -d
curl http://127.0.0.1:8080/health/ready
```

La primera vez, abrí `https://<tu PUBLIC_URL>/admin` para crear la cuenta de administración.

## Desarrollo

### Estructura

| Carpeta | Contenido |
|---------|-----------|
| `server/` | Solución .NET 10 (`OpenTrpg.slnx`): núcleo en `src/Core` (`OpenTrpg.Core.*`), módulo D&D 5e en `src/Systems/Dnd5e` (`OpenTrpg.Systems.Dnd5e.*`) y tests |
| `pubspec.yaml` | Raíz del workspace de pub: un solo `pubspec.lock` para los dos anfitriones y los paquetes (ADR 0014) |
| `app/` | Cliente Flutter (Android): anfitrión `opentrpg` (`lib/main.dart`, assets y fuentes) y tests en `app/test` |
| `desktop/` | Escritorio Flutter del DM (Linux): anfitrión `opentrpg_desktop` con la mesa (TV o proyector) en una segunda ventana |
| `app/packages/core/` | Paquete `opentrpg_core`: núcleo genérico (red, caché, tema, campañas, sesiones, inventario) y contrato `GameSystemUi` |
| `app/packages/dnd5e/` | Paquete `opentrpg_dnd5e`: módulo D&D 5e (catálogo, hoja, asistente, subida de nivel, grupo) |
| `deploy/` | Docker Compose con `api` y `postgres`; reverse proxy y SMTP a cargo del operador |
| `docs/` | Plan y ADR |

### Puesta en marcha

```bash
# Servidor (requiere .NET 10 SDK y una instancia de PostgreSQL)
cd server
dotnet build
dotnet test
dotnet run --project src/Core/OpenTrpg.Core.Api      # Swagger en http://localhost:8080/swagger

# Cliente Android
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# Escritorio del DM (Linux: clang, cmake, ninja-build, pkg-config, libgtk-3-dev, liblzma-dev y libsecret-1-dev)
cd desktop
flutter run -d linux
```

### Documentación

- [Plan maestro](docs/PLAN.md) y [especificaciones por fase](docs/specs)
- [Decisiones de arquitectura (ADR)](docs/ADR)
- [Paquetes de contenido](docs/content-packs.md) · [Exportar e importar](docs/export-import.md)
- [Cómo contribuir](CONTRIBUTING.md) y [reglas del proyecto](CLAUDE.md)

## Licencias y atribución

El código de este repositorio se publica bajo la licencia que indique `LICENSE`. El contenido de
reglas procede del **System Reference Document 5.1** de Wizards of the Coast, licenciado bajo
[Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/legalcode). Este
proyecto no está afiliado a Wizards of the Coast y no incluye material con copyright fuera del SRD.
