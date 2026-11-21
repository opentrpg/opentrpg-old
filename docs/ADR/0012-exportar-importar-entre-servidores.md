# ADR 0012 — Exportar e importar entre servidores

**Estado**: aceptado (2026-11-21). Fase 39 (`docs/specs/fase-39-exportar-importar.md`).

## Contexto

Un grupo que cambia de servidor (o que quiere llevarse una campaña a otra instancia) no tenía forma
de hacerlo sin copiar la base de datos entera. Hay dos necesidades distintas: mudar las cuentas de
una instancia y mudar una campaña concreta con todo lo que tiene. Las dos tocan datos personales y
la segunda recibe ficheros de fuera, así que el formato y sus límites importan tanto como la función.

## Decisión

### Usuarios (39A)

- `GET /api/v1/admin/users/export` (solo Admin, `campaignId` opcional) devuelve
  `{format: "opentrpg-users", version: 1, exportedAt, users: [{email, displayName, role, isActive,
  notificationsEnabled}]}` como descarga. **Nunca** lleva hash de contraseña, tokens de alta, de
  restablecimiento ni de refresco, `lastLoginAt` ni ids internos. El log solo dice quién exportó y
  cuántos usuarios.
- `POST /api/v1/admin/users/import` en dos pasos: `dryRun=true` informa (`create`, `skip`,
  `invalid` con motivo); sin él crea las cuentas nuevas **sin contraseña** y les emite su token de
  alta. `sendEmails` (por defecto `true`) envía el correo de alta a las cuentas activas. Un correo que
  ya existe no se toca; uno repetido en el archivo cuenta una vez. Límites: 5 MB, 10.000 usuarios.

**Por qué sin contraseñas**: un hash viaja igual de mal que una contraseña (se puede atacar sin
conexión) y los tokens son credenciales. El destino ya tiene el flujo de alta: cada persona elige su
contraseña con el correo. El coste es que todos tienen que volver a darse de alta, que es aceptable
para una mudanza ocasional.

### Campañas (39B): el archivo `.otrpg`

Un ZIP con:

| Entrada | Contenido |
|---|---|
| `manifest.json` | `format: "opentrpg-campaign"`, `version: 1`, `systemId`, versión del servidor, `exportedAt`, nombre, paquetes de contenido activos `[{id, version, name}]`, recuentos |
| `campaign.json` | `campaign` (nombre, descripción, zona horaria, avisos, opciones, oro del alijo), `members` (`exportId`, `displayName`, `role`; **sin correo**), `files`, `fogs`, `libraryDocuments` y `tables` (las filas de las tablas del núcleo) |
| `system/<systemId>.json` | lo que aporta el sistema mediante `ICampaignArchiveContributor` (D&D 5e: reglas de campaña y hoja de cada personaje) |
| `files/<sha256>` | bytes de imágenes de mapas, retratos, adjuntos y portadas de lore, documentos de la biblioteca y máscaras de niebla, una vez por hash |

- **Filas desde el modelo**: cada tabla archivada (`CoreArchiveTables`, y las del módulo) se escribe
  columna a columna desde el modelo de EF Core, con los valores que guarda la base de datos tras sus
  conversiones configuradas (enums y listas JSON como texto), igual en PostgreSQL y en SQLite. Cada
  tabla declara qué columnas son la campaña, referencias a otras tablas, usuarios (obligatorio u
  opcional) u objetos de catálogo. Un test exige que **toda columna `Guid`** esté clasificada, para
  que una referencia nueva nunca viaje sin reescribir.
- **Importar nunca fusiona**: crea una campaña nueva con ids nuevos y todas las referencias
  reescritas por un mapa de ids. El importador es el Owner y ocupa el lugar de cualquier usuario
  obligatorio (autor de lore, de sesiones, remitente de mensajes); los opcionales quedan vacíos.
- **Personajes sin dueño**: `OwnerUserId = null` y `PreviousOwnerName` con el nombre de origen como
  pista (columna nueva, migración `AddCharacterPreviousOwnerName`). El Owner los asigna con
  `PUT /characters/{id}/owner` (acción directa, notifica `character.updated`); entonces los mensajes
  secretos del personaje pasan al nuevo jugador.
- **Objetos de catálogo**: viajan por `source` e `index`, nunca su contenido. Si el destino no los
  tiene, la entrada queda como objeto hecho a mano con su nombre. El homebrew de la campaña sí viaja
  y solo puede volver como homebrew.
- **Paquetes de contenido**: solo se nombran. Si faltan, la importación exige `allowMissingPacks=true`
  y las opciones y dotes que venían de ellos salen en `invalidChoices` con `code: "pack-disabled"`.

**Qué no viaja**: usuarios, contraseñas y correos de los miembros; invitaciones y transferencias de
propiedad; recordatorios (se regeneran para las sesiones futuras) y RSVP; solicitudes de cambio y de
descanso pendientes (las resueltas sí, como historial); el contenido de los paquetes. Los documentos
de la biblioteca solo entran si ya existen en el destino (mismo hash) o si importa un administrador,
porque la biblioteca es de toda la instancia.

### Seguridad del archivo

El ZIP es entrada hostil:

- tamaño máximo `Import:MaxCampaignArchiveMb` (512), total descomprimido
  `Import:MaxCampaignArchiveUncompressedMb` (2048) y por JSON `Import:MaxCampaignArchiveJsonMb` (64);
  los ficheros, como mucho el máximo de subida. Se descomprime contando bytes y sin fiarse del tamaño
  declarado: una bomba se corta en el límite;
- 20.000 entradas; solo los nombres del formato (sin carpetas, `..`, rutas absolutas ni enlaces) y
  sin repetidos;
- el sha256 de cada fichero debe coincidir con su nombre; el tipo se decide por los bytes (como en una
  subida) y las imágenes deben tener una cabecera legible;
- JSON con profundidad máxima 32; cada valor se comprueba como lo haría la base de datos (obligatorio,
  longitud, enums, sin NUL) y las fechas se pasan a UTC;
- todo se valida antes de escribir; después se guardan los ficheros y se hace **un solo**
  `SaveChanges`. Si falla, los ficheros guardados se borran: no queda nada a medias.

## Consecuencias

- Las campañas se pueden mover entre instancias de distintas versiones mientras el formato siga en
  la versión 1: una columna que el destino no conoce se ignora y una que falta toma su valor por
  defecto. Renombrar una columna de una tabla archivada es un cambio de formato.
- Un sistema de juego nuevo exporta e importa sus datos implementando `ICampaignArchiveContributor`
  con las mismas tablas archivadas; sin contribuidor su campaña viaja solo con los datos del núcleo.
- La validación de dominio no se ejecuta fila a fila al importar (solo la del modelo); lo que entra
  es una campaña nueva del propio importador y no puede tocar datos de otras campañas.
