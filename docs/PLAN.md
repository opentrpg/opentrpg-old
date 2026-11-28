# OpenTRPG — Plan maestro

Companion app para sesiones **presenciales** de rol (hoy con el módulo D&D 5e): cada jugador lleva su personaje en Android,
el DM gestiona campaña, lore, mapas, tiendas y calendario, y un administrador del servidor crea los
usuarios. Servidor .NET autohospedado con Docker.

## Decisiones

| Tema | Decisión |
|------|----------|
| Cliente | Flutter (solo Android por ahora; iOS queda abierto) |
| Offline | Solo lectura: la app cachea el último estado; editar requiere red |
| Reglas / contenido | SRD 5.1 (2014), importado desde el dataset JSON de `5e-database` (MIT; contenido CC-BY 4.0 con atribución) |
| Hoja | Semiautomática: clase/raza/nivel → cálculo de modificadores, competencias, slots y rasgos; todo sobreescribible |
| Dados | Privados, sin tiempo real; historial local en el móvil |
| Email | SMTP del operador por variables de entorno (465 TLS implícito o 587 STARTTLS; CA propia con `SSL_CERT_FILE`) |
| Idioma | UI en español, contenido SRD en inglés (el DM puede renombrar) |
| Distribución | APK directo; endpoint de "última versión" para avisar de actualizaciones |
| Servidor en el cliente | URL configurable desde la app (LAN, VPN o dominio), con HTTP permitido y lista de servidores recientes; ver `docs/specs/cliente-servidor-configurable.md` |
| Mapas | Imagen con zoom + pines con notas enlazadas al lore; pines visibles u ocultos |
| Tiendas | Compra directa: descuenta oro, baja stock, ítem al inventario; DM abre/cierra tienda |
| Hosting | Docker Compose (api + postgres); la API escucha en un puerto del host y el operador pone delante su propio reverse proxy con TLS |
| Documentación | SRD 5.1 en PDF empaquetado (CC-BY); el admin sube otros PDF a la biblioteca de la instancia |

Los ADR en `docs/ADR/` detallan las decisiones con más impacto.

## Modelo de permisos

- Roles globales: `Admin` (crea usuarios, ve todo), `User`.
- Roles por campaña: `Owner` (único; por defecto el DM; transferible), `DM` (co-DMs), `Player`.
- Los ítems de un personaje pertenecen a la campaña; los ítems homebrew viven en la campaña.
- El jugador solo modifica ítems mediante operaciones: comprar/vender en tienda abierta, equipar,
  usar consumible, atunement.
- Auto-seguimiento en combate sin aprobación: HP, HP temporales, death saves, slots, recursos,
  condiciones, concentración, short/long rest.
- Todo lo demás pasa por `ChangeRequest` (pendiente / aprobado / rechazado): subir de nivel, editar
  stats o competencias, ítems a mano, ítems personalizados, oro fuera de una compra. El DM/Owner
  aplica estos cambios directamente.
- El Owner saliente queda como `DM` (o `Player` si elige) al transferir.

## Arquitectura

```
Android (Flutter) ──HTTPS/JSON──▶ Proxy del operador ──▶ API ASP.NET Core (.NET 10 LTS)
                                              ├─ PostgreSQL 17 (EF Core)
                                              ├─ Volumen /data/files (mapas, retratos, PDF, APK)
                                              └─ Worker (recordatorios → SMTP)
```

- Auth: usuarios locales, ASP.NET Identity + JWT (access corto) + refresh token rotatorio. Sin
  registro público. El admin crea el usuario; la API envía email con enlace de "establecer
  contraseña". Reset por email.
- Ficheros: volumen local; la API sirve `/files/{id}` con control de acceso por campaña y soporte
  de `Range` (PDF).
- Catálogo SRD: seed idempotente al arrancar desde `server/seed/srd/`.

## Modelo de dominio

- `User`, `RefreshToken`, `PasswordSetupToken`.
- `Campaign`, `CampaignMember` (role), `OwnershipTransfer`.
- `Character`, `CharacterClass` (multiclase simple), `CharacterOverride`, `CharacterSpell`,
  `CharacterResource`, `SpellSlotState`.
- Catálogo: `Race`, `Class`, `Subclass`, `ClassLevelFeature`, `Feature`, `Spell`, `ItemTemplate`
  (`campaignId` nulo = SRD, no nulo = homebrew), `Condition`.
- Inventario: `CharacterItem` (plantilla + overrides: name, description, damageDice, damageType,
  bonus, properties, weight, charges). Creación rápida = plantilla; avanzada = plantilla + overrides
  o ítem sin plantilla.
- `ChangeRequest`, `Shop`, `ShopItem`, `Transaction`.
- `LoreEntry` (markdown, visibilidad Player/DM, adjuntos), `LibraryDocument`, `Map`, `MapPin`.
- `GameSession` (numerada por campaña, con `SummaryMarkdown` que solo el DM edita), `Reminder`, `SessionRsvp`, `AppRelease`.

## Vistas del personaje

- **Detallada**: Resumen / Habilidades y competencias / Rasgos / Hechizos / Inventario / Notas.
- **Combate**: HP, AC, iniciativa, velocidad, death saves, condiciones, ataques con arma equipada,
  spell slots por nivel, recursos por rest, consumibles rápidos, short/long rest, dado rápido.
- **Panel por clase** (widget registrado por `classIndex`): Bárbaro (Rage, Reckless Attack), Mago
  (libro de hechizos, preparados, Arcane Recovery), Paladín (Lay on Hands, Divine Smite, Channel
  Divinity). El resto usa el panel genérico de recursos.

## Otras funcionalidades

- **Diario de sesiones**: solo el DM crea sesiones y escribe el resumen de cada una; todos los
  miembros lo leen en la pestaña "Diario" de la campaña, en orden cronológico.
- **Recordatorios**: `BackgroundService` que envía por SMTP (MailKit) los `Reminder` vencidos;
  offsets por defecto 24 h y 2 h, editables por campaña; zona horaria por campaña.
- **Biblioteca**: SRD en PDF como documento de sistema; el admin sube PDF (límite configurable);
  visor integrado, descarga para lectura offline, memoria de última página.
- **Dados**: parser (`2d6+3`, `1d20 adv/dis`, `4d6kh3`), tiradas desde la hoja; historial local.
- **Offline**: caché local (drift) por pantalla; aviso "sin conexión"; escrituras deshabilitadas.

## Asignación de modelos por tarea

No es viable ejecutar todo con Fable. Regla general: **Fable** diseña contratos, decide y revisa;
**Opus** implementa la lógica con reglas de negocio o seguridad; **Sonnet** implementa CRUD, UI y
tests convencionales; **Haiku** hace lo mecánico (DTOs, textos, plantillas, documentación).

| Tipo de tarea | Modelo | Motivo |
|---------------|--------|--------|
| Orquestación, diseño de dominio y contratos de API, revisión de cada fase, decisiones de seguridad | Fable 5.1 | Requiere criterio global y detectar errores sutiles |
| Auth/JWT, autorización por rol, `ChangeRequest`, cálculos de hoja, compra atómica, seed SRD, paneles por clase, caché offline | Opus 5.5 | Lógica con muchas ramas donde un error cuesta caro |
| CRUD de campañas/lore/mapas/calendario, pantallas Flutter, tests de integración, Docker/CI | Sonnet 5.5 | Trabajo estándar con patrón claro |
| DTOs y modelos Dart desde OpenAPI, textos de UI, plantillas de email, README, migraciones triviales | Haiku 4.5 | Mecánico y voluminoso |

| Fase | Fable | Opus | Sonnet | Haiku |
|------|-------|------|--------|-------|
| 1 Auth + admin | Contrato y revisión de seguridad | Servidor: usuarios, JWT, refresh, tokens de alta/reset | Flutter: login, sesión, pantalla admin | Plantillas de email |
| 2 Campañas | Reglas de roles y transferencia | Autorización por rol | CRUD servidor + Flutter | DTOs |
| 3 Catálogo SRD | Mapeo dataset → entidades | Importador y seed | Endpoints de consulta + buscador Flutter | Modelos Dart |
| 4 Personajes | Modelo de cálculo y overrides | Cálculos, `ChangeRequest`, creación semiautomática | Vista detallada Flutter | Textos |
| 5 Ítems y tiendas | Contrato de overrides | Compra/venta atómica, homebrew | UI inventario y tiendas | DTOs |
| 6 Combate y dados | Diseño de la vista | Paneles Bárbaro/Mago/Paladín, rests | Vista genérica, parser de dados | Textos |
| 7 Lore, mapas, biblioteca | Revisión | — | Todo (servidor + Flutter + visor PDF) | README |
| 8 Calendario y correos | Revisión | — | Sesiones, RSVP, worker SMTP | Plantillas |
| 9 Offline, APK, backups | Revisión | Caché offline (drift) | Aviso de versión, backups | README de despliegue |
| 10 Arreglos, `PublicUrl`, `/admin` | Contrato | — | Todo | — |
| 11 Modificadores de ítems | Contrato | Dominio y seed | UI | — |
| 12 Mesa del DM, mensajes, SignalR | Contrato y ADR 0006 | Todo | — | — |
| 13 Diseño, modos de vista, clases, tiempo real | Contrato y revisión visual | Paneles, shell, cliente SignalR | Sistema de diseño, Vista General | — |
| 14 Asistente de personaje | Contrato | — | Todo | — |
| 15 Paquetes de contenido | Contrato y ADR 0007 | Importador | UI admin | Docs del formato |
| 16 Juego guiado por el PHB | Contratos, datos SRD de elecciones, revisión | Hub endurecido, descansos aprobados, elecciones y subida de nivel, asistente, animaciones, iconos | Correcciones, conexión, peticiones, piel | — |

Cómo se aplica en la práctica: la sesión principal corre con Fable y lanza subagentes con el modelo
indicado (`Agent` con `model: opus | sonnet | haiku`), dándoles el contrato escrito en
`docs/specs/` y revisando su resultado antes de confirmar.

## Estado

Fases 0 a 36 implementadas y en `master` (cada una con su contrato en `docs/specs/`). Verificado en
este entorno: servidor compila sin avisos y pasa sus tests (SQLite en memoria); cliente sin
incidencias de análisis y con sus tests en verde. CI publica en cada push a `master` la imagen
`ghcr.io/<owner>/opentrpg-api:latest` y una release con el APK firmado. **No verificado aquí**
(sin PostgreSQL ni Android SDK): migraciones contra PostgreSQL real, aspecto de las fuentes variables
y los SVG en dispositivo, SignalR a través del reverse proxy, envío SMTP real, apertura de documentos
con aplicaciones externas. Primeros pasos recomendados: `docker compose pull && up -d`, abrir
`/admin` para crear el administrador, instalar el APK y hacer una partida de prueba con un DM y un
jugador en dos móviles; cualquier desviación se corrige sobre los contratos de `docs/specs/`.

## Fases

| Fase | Entregable | Verificación |
|------|------------|--------------|
| 0 | Esqueleto: solución .NET, Flutter, Docker Compose + Nginx, CI, CLAUDE.md, ADRs | `docker compose up` sirve `/health`; CI verde |
| 1 | Auth + admin: crear usuarios, email de alta, login/refresh, pantalla admin | Integración de alta y login; email capturado por el sender falso de los tests |
| 2 | Campañas: CRUD, miembros, roles, transferir ownership | Tests de autorización por rol |
| 3 | Catálogo SRD: seed + endpoints de consulta; buscador en la app | Conteo de hechizos/ítems tras seed |
| 4 | Personajes: creación semiautomática, cálculos, vista detallada, overrides, `ChangeRequest` | Tests de cálculo |
| 5 | Ítems: inventario, creación rápida/avanzada, homebrew, tiendas y compra | Compra atómica |
| 5b | Cliente: URL del servidor configurable en la app (LAN/VPN, HTTP permitido, certificado fijado opcional) | Cambiar servidor cierra sesión; probar conexión muestra versión |
| 6 | Vista de combate + paneles Bárbaro/Mago/Paladín + rests + dados | Prueba en emulador |
| 7 | Lore + mapas con pines + biblioteca de documentos | Pin oculto invisible al jugador; PDF offline |
| 8 | Calendario, RSVP, recordatorios SMTP, diario de sesiones con resumen del DM | Reminder enviado por el sender falso; jugador lee el resumen y no lo edita |
| 9 | Caché offline, aviso de actualización de APK, backups, README de despliegue | Modo avión muestra la hoja |
| 10 | Rasgos de subclase y objetos SRD visibles; `App:PublicUrl` obligatoria; primer admin desde `/admin` | `/admin` crea el admin una sola vez |
| 11 | Modificadores estructurados de ítems (característica, salvación, CA, ataque, daño…), HP máximo editable, escudo real | Ítem con +3 DES sube la hoja al equiparlo |
| 12 | Mesa del DM: roster, descansos forzados, daño/estados en lote, inventario de grupo (alijo y oro común), mensajes secretos; hub SignalR | Jugador recibe `party.rest` sin refrescar |
| 13 | Sistema de diseño místico, Vista General / Mesa del DM / Mi sesión, temas y paneles por clase, cliente SignalR | Rol decide la vista; contraste ≥ 4.5 |
| 14 | Asistente paso a paso de creación de personaje | Mago nivel 1 completo desde el móvil |
| 15 | Paquetes de contenido privados (importador + pantalla admin) | Subclase del paquete elegible en un guerrero |
| 16 | Descansos pedidos y aprobados, nivel concedido por el DM, asistente de subida con todas las elecciones del PHB, conexión clara y diagnóstico, hub endurecido, piel oscura con iconos propios y animaciones | Jugador pide descanso → DM aprueba → PG en vivo; subir de nivel exige completar las elecciones |
| 17 | Equipo inicial estructurado (kits de clase y trasfondo, elecciones, oro inicial) | El equipo elegido aparece en el inventario al activar |
| 18 | Preparación de conjuros obligatoria y categorías de conjuro | Un clérigo no entra en juego sin preparar |
| 19 | Elecciones forzadas que faltaban (tirada de características, raza y trasfondo, concentración, sintonización, tiradas al descansar) | Semielfo pide +1 a dos y dos habilidades |
| 20 | El DM no tiene personajes propios, solo PNJ que puede ceder | Ceder un PNJ a un jugador lo convierte en su personaje |
| 21 | Baratija inicial y límite de idiomas | d100 de baratija en el asistente |
| 22 | Personalidad del trasfondo y tablas de tirada | Oleada de magia salvaje tirable |
| 23 | Personalización: paletas, fuentes y opciones de apariencia | Seis paletas con contraste AA verificado por test |
| 24 | Lote de correcciones de juego (dados y críticos, conjuros en combate, invitaciones, peticiones detalladas, tienda con catálogo, bestias para druidas, scroll infinito, documentos externos) y nueva navegación | Ver `docs/specs/fase-24-correcciones-y-navegacion.md` |
| 25 | Paquetes de contenido completos: subrazas sobre razas existentes, recursos en rasgos, lanzadores de tercio, listas ampliadas, coste de opciones, compañero animal, oleada de magia salvaje y modificadores de rasgos | Ver `docs/specs/fase-25-paquetes-completos.md` |
| 26 | Detalle de lo que se elige: botón de detalle en selectores de conjuros, equipo, raza, clase, subclase y compañero; rasgo del trasfondo en el asistente | Ver `docs/specs/fase-26-detalles-en-elecciones.md` |
| 27 | Combate explicado: todo conjuro lanzable con detalle, desglose de ataque, CD, daño y curación, "Lanzar" con concentración, tipo de acción con color de paleta en conjuros, ataques y paneles de clase, y botones de detalle alineados | Ver `docs/specs/fase-27-combate-detalle-y-accion.md` |
| 28 | Fichas uniformes: rejilla de fichas iguales en Combate y Resumen (`StatTileGrid`/`StatTile`), iniciativa e inspiración sin romper el alto, habilidades fuera de Combate y pestaña Habilidades agrupada por característica con ventaja/desventaja, valores del compañero y etiquetas de espacios uniformes | Ver `docs/specs/fase-28-fichas-uniformes-y-habilidades.md` |
| 29 | Correcciones de uso: la próxima sesión del inicio caduca y desaparece con la campaña, descripciones en todas las elecciones de origen, altura y peso del personaje (tablas de raza en los paquetes y tirada en el asistente), selector de condiciones desplazable con información, concentración junto a las condiciones, botón de información en los rasgos de clase y navegación de la ficha y de Mi sesión en dos vistas (Combate y Detalle con subpestañas) | Ver `docs/specs/fase-29-correcciones-de-uso.md` |
| 30 | Inventario y contrato del framework (ADR 0009): clasificación de cada fichero del servidor y de la app como núcleo, 5e o mixto, contratos `IGameSystem` y `GameSystemUi` sobre papel, alias de rutas bajo `/api/v1/systems/dnd5e` y lista de pasos para las fases 31–33; sin cambios de código | Ver `docs/specs/fase-30-inventario-y-contrato.md` |
| 31 | Sistema por campaña: `Campaign.SystemId` (migración `AddCampaignSystemId`, `dnd5e` por defecto), registro de sistemas con `IGameSystem` mínimo y `Dnd5eSystem` (atribución del SRD), `GET /api/v1/systems`, `systemId` en los DTO de campaña y en el diálogo de creación de la app | Ver `docs/specs/fase-31-sistema-por-campana.md` |
| 32A | División del servidor: solución `OpenTrpg.slnx` con `OpenTrpg.Core.{Domain,Application,Infrastructure,Api,Api.Abstractions}` y `OpenTrpg.Systems.Dnd5e.{Domain,Application,Infrastructure,Api}`; `IGameSystem` completo con `Dnd5eSystem`; personaje del núcleo y `Dnd5eCharacters` en tabla propia; SRD embebido en el módulo; dinero con nombres neutros | Ver `docs/specs/fase-32-division-del-servidor.md` |
| 32B | Rutas del módulo 5e bajo `/api/v1/systems/dnd5e` (catálogo, personaje 5e, grupo, subida de nivel) sin alias; filtros `RequireCharacterSystem`/`RequireCampaignSystem` (404 si la campaña es de otro sistema); Swagger agrupado por sistema; la app usa las rutas nuevas y conserva el ámbito sin conexión de la Mesa del DM | Ver `docs/specs/fase-32-division-del-servidor.md` |
| 32C | Renombrado a OpenTRPG: imagen `ghcr.io/<owner>/opentrpg-api`, APK `opentrpg-X.Y.Z.apk`, proyecto Compose `opentrpg`, nombre de app, emisor JWT, remitente SMTP, plantillas y documentación; `applicationId` Android sin cambios | Ver `docs/specs/fase-32-division-del-servidor.md` |
| 33A | División de la app, capas de datos: contrato `GameSystemUi` (`lib/core/systems`) con registro por `campaign.systemId` y `UnsupportedSystemUi`; modelos de personaje, objetos y sesión partidos en núcleo (con `raw`) y 5e (`lib/systems/dnd5e`); repositorio y controlador 5e aparte; rutas y eventos 5e declarados por el módulo; test de capas; paquete Dart `opentrpg`, `OpenTrpgApp` y `applicationId` `com.opentrpg.app` | Ver `docs/specs/fase-33-division-de-la-app.md` |
| 33B | División de la app, paquetes: todas las páginas del núcleo usan el contrato; workspace de pub con `app` (anfitrión: `main.dart`, `app.dart`, assets y fuentes), `app/packages/core` (`opentrpg_core`) y `app/packages/dnd5e` (`opentrpg_dnd5e`); test de capas por paquete; canal de plataforma `com.opentrpg/trust`; tests del anfitrión (sistemas, rutas 5e, assets y fuentes) | Ver `docs/specs/fase-33-division-de-la-app.md` |
| 34A | Paquetes por campaña, servidor: `ContentPacks` sustituye a `CatalogImports` (SRD registrado como paquete base), `CampaignContentPacks` con `GET/PUT /api/v1/campaigns/{id}/content-packs` (Owner/DM, `unknown-pack`, `missing-requirement`, evento `campaign.updated`), formato de paquete **v3** único (clases completas con lanzamiento por tabla, dotes, razas, equipo con armas de fuego, conjuros, criaturas, condiciones, reglas y vocabularios; `requires`), tablas `Dnd5eCreatures`, `Dnd5eRules` y `Dnd5eReferenceEntries`, ámbito de catálogo por campaña en hoja, asistente, tienda y compendio (`?campaignId=`, motivo `pack-disabled`), rutas `catalog/rules` y `catalog/reference/{kind}`; `docs/content-packs.md` reescrito | Ver `docs/specs/fase-34-paquetes-por-campana.md` |
| 34B | Paquetes por campaña, app: paquetes con sistema, formato y marca base en Admin → Contenido; sección "Paquetes de contenido" en Ajustes de campaña (Owner/DM, interruptores y aviso de `requires`; jugadores en solo lectura); compendio desde la campaña con selector de fuente y "Solo lo activo en la campaña"; pestaña Reglas; detalle de clase con recursos, lanzamiento y multiclase; criaturas con reacciones y acciones legendarias; asistente, conjuros, condiciones y editor de hoja limitados a los paquetes activos; motivo `pack-disabled`; recarga por `campaign.updated` | Ver `docs/specs/fase-34-paquetes-por-campana.md` |
| 34C | SRD como paquete v3: conversor `server/tools/SrdPack` (`dotnet run --project tools/SrdPack`) genera `seed/srd-5.1.pack.json` (formato 3, `id: srd`, aviso CC-BY 4.0 en `attribution`); el módulo 5e importa el paquete embebido como base en el arranque por el mismo validador e importador que los paquetes de instancia; `SrdSeeder`, `SrdDataset` y mapeos eliminados; ampliaciones opcionales del formato 3 (`attribution`, `skills`, `traits` compartidos, tablas de conjuros por nivel, `features` sueltas, `contents` de equipo, `damage` múltiple); test de equivalencia con `Fixtures/srd-before-34c.json` (29 diferencias aceptadas y documentadas, entre ellas las mejoras de característica del pícaro corregidas) | Ver `docs/specs/fase-34-paquetes-por-campana.md` |
| 35B1 | Creación y subida de nivel para paquetes de terceros: lanzamiento sin espacios por puntos de golpe (`hitPoints`: nivel máximo, coste, usos; acción `class-actions/hit-point-cast`) y solo rituales (`ritualsOnly`, `treatAsRitual`); lanzamiento `pact`/`table` en subclases y subclase lanzadora sobre clase de trucos; multiclase con `anyOf` y competencias por nivel; equipo y armaduras exóticos, armas de fuego y bombas como competencias; prerrequisitos ampliados en opciones y subclases; `alsoFrom` y `from` entre conjuntos; `grants.options`; elecciones dentro de opciones y dotes (`SavingThrow`, `Weapon`); dotes de herencia y solo de creación; **niveles auxiliares** (`isAuxiliary`, desde el nivel 2, prerrequisitos, `countsAsCasterLevel`); **dotes iniciales** con ajuste de campaña `starterFeatsEnabled` (`GET/PUT .../campaigns/{id}/rules`), sección "Contenido y reglas" y paso "Contenido" al crear campaña; 5 migraciones; test de flujo al nivel 20 con nivel auxiliar | Formato en `docs/content-packs.md` |
| 35B2 | Reglas de hoja para paquetes de terceros: modificadores con fórmula (`classLevel`, `characterLevel`, `mod:x`), CA por fórmula (`ArmorClassFormula`), resistencias, inmunidades e inmunidades a estados en `grants` (fijas o a elegir con la elección `Resistance`), rango de crítico en ataques y conjuros, CD de clase (`saveDc`) y bonos a CD/ataque de trucos, bonos a pasivas (Investigación y Perspicacia pasivas en la hoja), máximo de característica, tamaño y carga, umbral de fallos de salvación de muerte, recuperación de todos los dados de golpe, quitar salvaciones y reducir habilidades de clase, velocidades de nado/trepar/vuelo, armas naturales como ataques, reglas de armas (`addAbilityToDamage`, `requires`, `alternate`, `firearm.era`, `attunementClasses`); columna `PropertyTags` y filtro `?group=` del catálogo de objetos; todo con desglose | Formato en `docs/content-packs.md` |
| 35B3 | Recursos, compañeros y objetos para paquetes de terceros: recursos con tabla y fórmula a la vez y `ResourceMaxBonus`, recarga al tirar iniciativa y por dado (`POST .../resources/initiative`, `.../recharge-roll`), recursos en rasgos de raza, conjuros concedidos con usos en dotes y opciones; **varios compañeros** por personaje de lista cerrada con presupuesto de VD, PG por fórmula y bonos por BC (`POST/PUT/DELETE .../companions`); **mejora por instancia de objeto** ligada a un rasgo (`PUT .../items/{id}/enhancements`, o `ChangeRequest` `ItemEnhancement`) con `reference.armorProperties`; injertos con un espacio por zona; etiquetas de conjuro (`reference.spellTags`, `filter.tags`, listas ampliadas, `?tag=`); dotes repetibles; override de la característica de lanzamiento; salvación a elegir y habilidades que quita una dote; 3 migraciones | Formato en `docs/content-packs.md` |
| 35C | Paquete privado completo de un suplemento de 5e (fuera del repositorio) construido con scripts por capítulo; paquete v3 con 10 clases nuevas, 13 niveles auxiliares, 72 subclases para las clases del SRD, 5 razas con 9 subrazas, 40 dotes, 138 conjuros con etiquetas, 262 objetos (armas de fuego, exóticas, mágicos, injertos), 30 criaturas, 129 reglas y 7 tablas; `PrivateThirdPartyPackTests` (se omite sin `content-packs/private-third-party.json`) importa el paquete, lo activa y sube por la API 22 personajes (cada clase y raza nueva, y los 13 niveles auxiliares) al nivel 20 sin elecciones inválidas, y comprueba que una hoja SRD no cambia con el paquete desactivado. Huecos del módulo corregidos de paso: `firearm.misfire` opcional, validación de `attunementClasses`, opciones que exigen la subclase elegida en el mismo nivel, opción ofrecida por dos elecciones de una subida, y elecciones de nivel 1 de la clase inicial (estilo de combate, pericias, enemigo predilecto) pedidas en la creación y recuperadas al subir | Formato en `docs/content-packs.md` |
| 36 | Mapas: etiquetas con posición propia (`labelOffsetX/Y`), puntos que llevan a otro mapa de la campaña (`linkedMapId`, `null` para el jugador si el destino es solo del DM; al borrar el destino queda en `null`) y niebla de guerra (`GET/PUT/DELETE /maps/{id}/fog`, PNG gris de 8 bits con la proporción del mapa ±2 %, ≤ 4096 px y 2 MB, ETag por revisión, `If-Match` → 412; los puntos bajo la niebla, cobertura ≥ 140, no llegan al jugador); eventos `map.updated` y `map.fog.updated` (solo a DM/Owner si el jugador no ve el cambio); app: niebla opaca para el jugador y semitransparente para el DM con "Ver como jugadores", etiquetas desplazadas, "Abrir mapa" y refresco por eventos; ADR 0011 | Ver `docs/specs/fase-36-mapas-etiquetas-enlaces-niebla.md` |
| 38 | Condiciones, requisitos y disparadores visibles para cualquier sistema (ADR 0010): contrato del núcleo `RequirementDto` (`met`/`unmet`/`judged`/`unknown`, `reason`, `source`), `trigger` (una línea, ≤ 160) y `ElementUsesDto` con desglose del máximo, en servidor (`OpenTrpg.Core.Application.Requirements`) y app (`opentrpg_core`); el módulo 5e traduce cada prerrequisito (`minLevel`, características, `anyOf`, `options`, `subclasses`, `races`, `proficiency`, `spellcasting`, `classFeature`…) y `prerequisitesText` sin campos estructurados a `judged`; `features` del personaje con el nivel que piden, dotes con requisitos y usos, opciones del plan de subida y conjuros con `concentration`/`ritual` normalizados (también desde la duración y el tiempo de lanzamiento, filtros del catálogo incluidos); campo `trigger` en hechizos, rasgos, dotes y opciones del paquete (migración `AddElementTriggers`); app: `RequirementChips` (cuatro estados distinguibles sin color), "Se activa: …", lo no cumplido atenuado sin botón de uso y filtro "Disponibles ahora" en rasgos, opciones, dotes y conjuros; tests de arquitectura en los dos lados | Ver `docs/specs/fase-38-condiciones-y-requisitos.md` |
| 39 | Exportar e importar entre servidores (ADR 0012): usuarios sin contraseña ni tokens (`GET/POST /api/v1/admin/users/export|import`, `dryRun`, `sendEmails`, 5 MB, 10.000) y campañas como archivo `.otrpg` (`GET /campaigns/{id}/export` del Owner o Admin, `POST /campaigns/import` con `dryRun` y `allowMissingPacks`): campaña nueva con ids nuevos, tablas desde el modelo con toda columna `Guid` clasificada, contrato `ICampaignArchiveContributor` (5e: reglas y hojas), paquetes solo nombrados (`pack-disabled` si faltan), ZIP tratado como hostil (nombres, enlaces, bombas, hash, tipo por los bytes, límites `Import:*`) y guardado en una transacción; personajes sin dueño con `previousOwnerName` (migración `AddCharacterPreviousOwnerName`) y pantalla Asignar personajes; app: Admin › Usuarios, Ajustes › Exportar campaña, Inicio › Importar campaña | Ver `docs/specs/fase-39-exportar-importar.md` y `docs/export-import.md` |
| 40 | Navegación, Mesa del DM e Inicio en la identidad de resina: barra de campaña con flecha atrás "Campañas", nombre con el rol debajo (baja a dos líneas antes de recortarse), una sola acción visible ("Por aprobar" con descansos y solicitudes para el DM, "Mensajes" para el jugador) y el resto en el menú con icono y texto; Mesa del DM con "Por aprobar" arriba (solo si hay algo, filete y título dorados, tres peticiones con resumen, "Revisar" y "Aprobar", "Ver todas (N)"), Grupo en filas (aro de resina, barra de PG fina en sangre con ≤ 25 %, PG tabulares) y Acciones de grupo en 2 columnas; Inicio con Próxima sesión ("Abrir a" el personaje o "Abrir la mesa", confirmados) y Tus campañas (personaje o "Diriges · N jugadores", avisos en dorado), sin pie del servidor; regla del dorado reservado (`ReservedGold`): Acción adicional con tono propio, "Quizás" y "Reconectando…" en `arcane`, "En vivo" en `moss`, acento sin clase en `ember`; fuera `RuneBorderPainter` y la semilla de `RuneCard` | Ver `docs/specs/fase-40-navegacion-mesa-inicio.md`; test que recorre Inicio, Mesa del DM y Mi sesión (oscuro y claro) y falla con dorado fuera de `ReservedGold` |
| 41 | Glosario en español para los términos del sistema (ADR 0013): glosario cerrado por `index` del SRD (`app/packages/dnd5e/lib/i18n/glossary.dart`: clases y subclases, razas y subrazas, 13 tipos de daño, propiedades y categorías de arma y armadura, 50 armas y armaduras mundanas, 15 condiciones y concentración, 8 escuelas, tamaños, tipos de criatura e idiomas) con test de cobertura contra el seed del SRD; un índice desconocido muestra el original. Aplicado en cabecera, lista de personajes, roster y hoja del DM, ataques ("1d8 + 3 cortante", "Versátil (1d10 + 3)"), condiciones, dados de golpe, inventario, tiendas (contrato `GameSystemUi.itemDisplayName`/`itemSubcategoryLabel`/`itemSearchIndexes`), compendio (título en español, original atenuado, búsqueda por los dos nombres con `alsoIndexes`), asistente y subida de nivel. Paquetes: `localizedNames: {"es"}` en clases, subclases, razas, subrazas, objetos y condiciones (≤ 100, una línea, no en `extends`; migración `AddCatalogLocalizedNames`) | Ver `docs/specs/fase-41-glosario-espanol.md` y `docs/content-packs.md` |
| 42 | Escritorio Flutter para el DM, primera entrega (ADR 0014): `desktop/` como otro anfitrión del workspace de pub, que pasa a la raíz del repositorio con un solo `pubspec.lock`; `OpenTrpgApp` y `hostOverrides` en el núcleo; Linux con ventana de 1400×900 (mínima 1100×700) y assets por enlace a `app/assets`. Núcleo adaptativo (`AdaptiveScaffold`): rail desde 840 dp y lista y detalle desde 1200 dp en Personajes, Lore y Mapas, Mesa del DM en dos columnas (`PartyColumnsBuilder`); mapa a pantalla completa para el DM con islas (mapas, mesa, herramientas), atajos de una letra desde un registro con hoja de "?" y anulados con foco en un campo; pincel de niebla (Revelar, Cubrir, `[` `]`, `Ctrl+Z`, guardado con `PUT /maps/{id}/fog` e `If-Match`, 412 → recarga y aviso); la mesa (TV o proyector) en una segunda ventana con `desktop_multi_window` que solo recibe lo que se lleva con "Llevar a la mesa" (`L`), pausa (`B`) y borde "En vivo en la mesa"; job de CI con `flutter build linux` | Ver `docs/specs/fase-42-escritorio-flutter.md`; tests de escritorio con el `pumpRealApp` de `app/test` |
| 43 | Las pantallas que el rediseño no había revisado: tienda con cabecera fija del dinero de quien compra ("Tienes 8 ppt 7 po…"), precio tabular, "Comprar" tonal y lo que no alcanza atenuado con el motivo; asistente con un icono por paso, total de pasos fijo desde el principio (los que no aplican, huecos con "no aplica" y saltados), opciones en Atkinson 700 (`optionTitleStyle`), equipo sin nombres repetidos y con encabezados y categorías del glosario, y método de características en una palabra por segmento con la explicación debajo; compendio con datos clave en rejilla (`FactGrid`), medida de lectura de 640 dp, tabla de niveles con degradado de desplazamiento (`HorizontalScrollHint`) y unidades de hechizo y tipos de objeto mágico en el glosario (`spellMeasureLabel`, "Objeto maravilloso"); estados vacíos con `EmptyState` (Inicio con "Nueva campaña", "Importar campaña" y "Si tu DM te invita, la verás aquí"; inventario con "Añadir objeto"); títulos de barra a dos líneas antes de recortarse (`fittingTitleAppBar`: subida de nivel y tienda); insignia "Hecha" neutra; chips del inventario agrupados | Ver `docs/specs/fase-43-pantallas-restantes.md`; `app/test/remaining_screens_test.dart` a 400 dp, 1.0 y 1.3x con las fuentes reales, grupo de diseño de `wizard_test.dart` y cobertura de unidades en `glossary_test.dart` |
| 44 | Los tres P1 de la puntuación independiente: el botón de dados de la hoja (Combate y Detalle, inventario incluido) pasa a una franja propia de 72 dp bajo el contenido (`DiceDock`, `diceDockHeight`) y nunca tapa un control, en reposo ni al final; las listas de la hoja acaban con 24 dp (`sheetListBottomPadding`) y en apaisado el dado vuelve a flotar con `fabClearance`; "Deshacer" de 5 s tras Daño, Curar, PG temporales, estados, agotamiento y concentración ("−7 PG a Thorin", "Envenenado añadido") con una sola escritura de auto-seguimiento que devuelve solo lo que tocó ese cambio (`planUndo`) y avisa en vez de pisar un cambio posterior; `PATCH …/combat` acepta `concentratingOnSpellIndex` para devolver la concentración que terminó un daño; tienda con "Comprar" deshabilitado cuando no alcanza (un toque explica cuánto falta), selector "Compras con …" en la cabecera y diálogo sin elección de personaje que no deja pasar del dinero | Ver `docs/specs/fase-44-p1-puntuacion.md`; `app/test/dice_dock_test.dart` (400 dp, 1.0 y 1.3x, Combate e Inventario, en reposo y al final), `app/test/combat_undo_test.dart`, grupo de tiendas de `items_test.dart` y `Combat_update_restores_the_concentration_a_damage_ended_in_one_write` |
| 45 | Combate del DM: combate en curso en el servidor (`Dnd5eEncounter`, migración `AddEncounters`, rutas `/encounter`, evento `encounter.updated`) con iniciativa, turnos y criaturas del compendio; vida con reglas 5e (temporales que no se acumulan, daño a varios, deshacer); actitud con color y filtro; foto de combatiente; menú contextual; hojas en pestañas y ventanas flotantes | Ver `docs/specs/fase-45-combate-del-dm.md` |
| 46 | Interfaz de PC: barra lateral con los lugares de la app y de la campaña, pestañas con un router cada una (conservan su estado y se guardan por usuario), teclas y clic derecho; Android sin cambios. Por etapas: armazón primero, luego una sección por vez | Ver `docs/specs/fase-46-interfaz-de-pc.md` |

## Verificación end-to-end

1. `cd server && dotnet build && dotnet test`.
2. `cd app && flutter analyze && flutter test`.
3. `cd deploy && cp .env.sample .env && docker compose pull && docker compose up -d`, abrir
   `https://<host>/admin` a través del proxy para crear el administrador, luego crear un usuario
   desde la app y recibir el correo en tu SMTP.
4. `flutter build apk --release`, instalar en emulador, crear personaje, comprar en tienda, modo
   combate, gastar un slot; modo avión y comprobar que la hoja sigue visible.
