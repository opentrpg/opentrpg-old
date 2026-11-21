# OpenTRPG

Companion app para campañas de Dungeons & Dragons 5e en sesiones presenciales. Cada jugador
lleva su personaje en Android; el DM gestiona la campaña, el lore, los mapas, las tiendas y el
calendario. El servidor es ASP.NET Core y se autohospeda con Docker.

- Plan maestro: [docs/PLAN.md](docs/PLAN.md)
- Decisiones de arquitectura: [docs/ADR](docs/ADR)
- Lineamientos para contribuir: [CLAUDE.md](CLAUDE.md)

## Estructura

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

## Puesta en marcha rápida

```bash
# Servidor en local (requiere .NET 10 SDK y una instancia de PostgreSQL)
cd server
dotnet build
dotnet test
dotnet run --project src/Core/OpenTrpg.Core.Api      # Swagger en http://localhost:8080/swagger

# Despliegue con Docker
cd deploy
cp .env.sample .env                  # editar valores
docker compose pull && docker compose up -d
curl http://127.0.0.1:8080/health/ready
# Primera vez: abre https://<tu PUBLIC_URL>/admin para crear el administrador

# Cliente
cd app
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080

# Escritorio del DM (Linux: clang, cmake, ninja-build, pkg-config y libgtk-3-dev, liblzma-dev y libsecret-1-dev)
cd desktop
flutter run -d linux
```

## Licencias y atribución

El código de este repositorio se publica bajo la licencia que indique `LICENSE`. El contenido de
reglas procede del **System Reference Document 5.1** de Wizards of the Coast, licenciado bajo
[Creative Commons Attribution 4.0](https://creativecommons.org/licenses/by/4.0/legalcode). Este
proyecto no está afiliado a Wizards of the Coast y no incluye material con copyright fuera del SRD.
