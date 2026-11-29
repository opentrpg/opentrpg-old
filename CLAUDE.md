# CLAUDE.md — Lineamientos del proyecto OpenTRPG

OpenTRPG: companion app para campañas de rol (hoy con el módulo de Dungeons & Dragons 5e) en sesiones **presenciales**.
Servidor ASP.NET Core autohospedado con Docker; cliente Flutter (Android) y escritorio Flutter
para el DM (Linux primero, ADR 0014).

## Regla de privacidad (obligatoria)

Este repositorio es público. **Nunca** incluir en código, documentación, seeds, tests, logs de
ejemplo, commits ni issues:

- correos electrónicos reales, nombres o apodos de personas reales;
- dominios, IPs, puertos expuestos o rutas de servidores reales;
- contraseñas, claves JWT, API keys, cadenas de conexión con credenciales.

Usar siempre valores ficticios (`admin@example.com`, `dnd.example.com`, `change-me`) y
mantenerlos en `deploy/.env.sample`. Los valores reales viven solo en `deploy/.env`, que está
en `.gitignore`.

## Estructura

```
server/   solución .NET: núcleo en src/Core (OpenTrpg.Core.*), módulo 5e en src/Systems/Dnd5e
          (OpenTrpg.Systems.Dnd5e.*, con seed/srd) y tests/
pubspec.yaml  raíz del workspace de pub (un solo pubspec.lock en la raíz, ADR 0014)
app/      app Flutter: app/ (anfitrión Android `opentrpg`: lib/main.dart, assets, fuentes y los
          tests del núcleo en test/), packages/core (`opentrpg_core`: lib/core y
          lib/features/<feature>; no depende de 5e) y packages/dnd5e (`opentrpg_dnd5e`: catálogo,
          hoja, asistente, subida de nivel, grupo)
desktop/  anfitrión de escritorio `opentrpg_desktop` (Linux): main.dart, la ventana de la mesa,
          assets como enlace a app/assets y sus tests (con los helpers de app/test)
deploy/   docker-compose.yml, .env.sample, backup.sh, README.md (reverse proxy del operador)
docs/     PLAN.md (plan maestro) y ADR/ (decisiones de arquitectura)
```

## Comandos

```bash
# Servidor
cd server && dotnet build && dotnet test
cd server && dotnet run --project src/Core/OpenTrpg.Core.Api   # http://localhost:8080/swagger
cd server && dotnet ef migrations add <Nombre> -p src/Core/OpenTrpg.Core.Infrastructure -s src/Core/OpenTrpg.Core.Api

# Cliente
cd app && flutter pub get && flutter analyze && flutter test   # analyze recorre los 3 paquetes
cd desktop && flutter analyze && flutter test && flutter build linux   # escritorio (apt: clang,
                                                               # cmake, ninja-build, libgtk-3-dev)
cd app/packages/core && dart run build_runner build --delete-conflicting-outputs   # caché drift
cd app && flutter run   # la URL del servidor se configura dentro de la app (pantalla "Servidor")
cd app && flutter build apk --release --dart-define=API_BASE_URL=https://dnd.example.com

# Despliegue
cd deploy && cp .env.sample .env && docker compose pull && docker compose up -d
```

## Decisiones fijadas (ver docs/ADR)

- Reglas: **SRD 5.1 (2014)**. UI en **español**; textos de reglas y nombres propios del contenido
  (hechizos, rasgos, dotes) como vienen del SRD o del paquete. Los términos del sistema que la UI
  muestra a menudo (clases, razas, tipos de daño, propiedades, armas y armaduras mundanas,
  condiciones, escuelas, idiomas) y también los objetos mágicos del SRD salen en español de un
  glosario indexado por el `index` del SRD (`app/packages/dnd5e/lib/i18n/glossary.dart`, ADR 0013),
  con el original atenuado en el detalle; los paquetes dan los suyos con `localizedNames`.
  Atribución CC-BY 4.0 obligatoria en la app y en el README.
- Hoja de personaje **semiautomática**: la app calcula a partir de clase/raza/nivel; cualquier
  valor calculado puede sobreescribirse (`CharacterOverride`) y la UI lo marca.
- **Origen de cada punto**: todo valor con bonificación viaja con su desglose
  (`breakdowns` en la hoja, `attackBreakdown`/`damageBreakdown` en los ataques) y la UI lo muestra
  con un toque (`StatValue`). Nunca se muestra un `+X` sin poder explicarlo.
- **Tiempo real solo para eventos de campaña** (ADR 0006): hub SignalR en `/hubs/campaign` que
  notifica ids (`character.updated`, `party.rest`, `message.received`…); el cliente vuelve a pedir
  por HTTP. Dados privados con historial local.
- **Offline solo lectura**: la app cachea el último estado; las escrituras se deshabilitan sin red.
- Hosting: Docker Compose solo con `api` y `postgres`; la API escucha en un puerto del host y el
  operador pone su propio reverse proxy con TLS. La URL pública se configura con `App:PublicUrl`
  (obligatoria, `PUBLIC_URL` en `.env`) y es la que llevan los correos. El primer administrador se
  crea desde `https://<host>/admin` la primera vez.
  Email por **SMTP del operador** (465 TLS implícito o 587 STARTTLS; CA propia vía `SSL_CERT_FILE`).
- La app Android confía en los certificados de usuario del dispositivo (CA propia) y permite fijar
  la huella de un certificado por host.
- Distribución: APK y AppImage en las releases públicas de GitHub; la app las consulta cuando el
  usuario lo pide o encendió el aviso al abrir (sin red no pedida).
- **Versionado semántico con GitVersion** (`GitVersion.yml`, ADR 0008): la versión sale del tipo de
  los commits (Conventional Commits): `feat` sube la menor, `fix`/`perf` el parche, `!` o
  `BREAKING CHANGE:` la mayor y el resto no sube. En cada push a `master` con subida, la CI
  etiqueta `vX.Y.Z` y publica APK, AppImage e imagen con esa versión; sin subida no hay release.
  No editar la versión a mano.
- Documentación oficial: **solo el SRD en PDF** (CC-BY) se empaqueta. Nada con copyright de
  Wizards of the Coast en el repo. El administrador puede subir otros PDF a la biblioteca de la
  instancia y **paquetes de contenido** JSON (ADR 0007, `docs/content-packs.md`) que viven solo en
  su base de datos; `content-packs/` está en `.gitignore` y los ejemplos son ficticios.
- Fuentes e iconos empaquetados: Almendra, Cinzel e IM Fell English (títulos) y Source Sans 3,
  Atkinson Hyperlegible Next y Lora (texto), todas SIL OFL con su aviso de licencia en
  `app/assets/licenses/`, e iconos **propios** dibujados en `app/assets/icons/` (licencia del
  proyecto). Identidad "dados de resina" (`DESIGN.md`): seis sets con variante oscura y clara
  (`app/packages/core/lib/core/theme/palettes.dart`, contraste AA verificado por test; Nebulosa
  por defecto, Ónix el sobrio); por defecto Cinzel en títulos y Atkinson Hyperlegible Next en el
  texto. El usuario elige set, modo y fuentes en "Personalización". Ningún color fijo fuera de los
  tokens; el dorado solo para lo que espera decisión o el turno (`ReservedGold`).
- Descansos corto y largo los **pide** el jugador y los aprueba el DM; el nivel lo **concede** el DM
  y el jugador completa el asistente de subida (PG por tirada física; dotes siempre disponibles).

## Modelo de permisos

- Roles globales: `Admin` (crea usuarios, gestiona biblioteca), `User`.
- Roles por campaña: `Owner` (único, transferible), `DM` (co-DMs nombrados por el Owner), `Player`.
- Los ítems de un personaje pertenecen a la campaña. El jugador solo los modifica mediante
  **operaciones**: comprar/vender en tienda abierta, equipar, usar consumible, atunement.
- **Auto-seguimiento en combate sin aprobación**: HP, HP temporales, death saves, slots, usos de
  recursos, condiciones, concentración, short/long rest.
- Todo lo demás (subir de nivel, editar stats, ítems a mano, ítems personalizados, oro fuera de
  compras) crea un `ChangeRequest` que el DM aprueba o rechaza. **El DM/Owner aplica directo y
  nunca pasa por aprobación dentro de su campaña**; además dispone de acciones de grupo
  (`/systems/dnd5e/campaigns/{id}/party/*`) y mensajes secretos a personajes concretos.
- Un jugador solo ve la hoja de sus propios personajes.
- Vistas de campaña: General (todos), Mesa del DM (solo rol DM/Owner) y Mi sesión (solo Player).

## Convenciones de código

- .NET: Clean Architecture ligera. `Domain` sin dependencias; `Application` con casos de uso,
  DTOs y validación (FluentValidation); `Infrastructure` con EF Core/Npgsql, SMTP y ficheros;
  `Api` solo con endpoints, auth y hosting. Nunca exponer entidades EF en la API.
- Migraciones EF con nombre descriptivo en PascalCase. Seed del SRD idempotente.
- Tests: xUnit. Cálculos de hoja en `OpenTrpg.Systems.Dnd5e.Domain.Tests`; integración con SQLite en
  memoria en `OpenTrpg.Core.Api.Tests` (y `OpenTrpg.Systems.Dnd5e.Api.Tests` para las rutas del módulo).
- Flutter: núcleo en `app/packages/core/lib/core` (http, auth, caché, tema, i18n) y
  `app/packages/core/lib/features/<feature>/{data,domain,ui}`; lo de D&D 5e en
  `app/packages/dnd5e/lib/<feature>/...`, conectado por el contrato `GameSystemUi`. Entre paquetes,
  `package:opentrpg_core/...` y `package:opentrpg_dnd5e/...`; dentro de un paquete, relativas.
  Riverpod para estado, `dio` para HTTP, `drift` para caché. Textos de UI en `lib/l10n`.
- Nombres de código, entidades y endpoints en inglés; textos visibles al usuario en español.
- Flujo y commits en `CONTRIBUTING.md`: issue → rama `change/<nombre>` → PR con `Closes #N` (título
  con formato de commit) → a `master` por fast-forward de los mismos commits con los checks en
  verde, nunca con el botón de merge ni directo a `master`.
- Commits en **Conventional Commits en inglés** (`feat(encounter): ...`), en imperativo, uno por
  cosa terminada, con el tipo según lo que cambia para el usuario (si hay duda, el mayor). Sin
  rastros de IA en commits, PR ni issues (ni `Co-Authored-By`, ni "Generated with", ni nombres de
  modelos, ni enlaces de sesión) y sin datos personales (rutas, usuarios, nombres de máquina).
- Los PR de arreglos justifican: por qué es un defecto, por qué no es una función nueva, a quién le
  pasa y qué mejora de forma comprobable (`.github/pull_request_template.md`).

## Uso de modelos

Ver "Asignación de modelos por tarea" en `docs/PLAN.md`. La sesión principal (Fable) diseña y
revisa; la implementación se delega a subagentes Opus/Sonnet/Haiku según esa tabla, siempre con
un contrato escrito en `docs/specs/<fase>.md`.
