# Fase 39 — Exportar e importar usuarios y campañas entre servidores

Contrato de la fase. Sirve para mudar una instancia o una campaña a otro servidor de OpenTRPG.
Decisiones del usuario:

- **Los usuarios viajan sin contraseña**: ni hash ni tokens. En destino reciben el correo de alta
  y eligen contraseña con el flujo que ya existe.
- **La campaña viaja completa.** En destino, el Owner reasigna los personajes a los usuarios.

Dos piezas independientes:
- **39A. Usuarios del servidor.**
- **39B. Archivo de campaña.**

Ambas son genéricas para cualquier sistema de juego: el núcleo exporta lo suyo y cada sistema
(`IGameSystem`) aporta sus datos.

## 39A. Usuarios

**Exportar** (`GET /api/v1/admin/users/export`, solo Admin; filtro opcional `campaignId` para los
miembros de una campaña):

```json
{ "format": "opentrpg-users", "version": 1, "exportedAt": "...",
  "users": [ { "email": "jugadora@example.com", "displayName": "...", "role": "User",
               "isActive": true, "notificationsEnabled": true } ] }
```

- Nunca incluye `PasswordHash`, tokens de contraseña ni de refresco, `LastLoginAt` ni ids
  internos.
- Respuesta `application/json` con `Content-Disposition: attachment`. El acceso queda en el log
  sin datos personales (solo cuántos usuarios y quién exportó).

**Importar** (`POST /api/v1/admin/users/import`, solo Admin), en dos pasos:

1. `?dryRun=true` devuelve un informe:
   - `create`: usuarios nuevos;
   - `skip`: el correo ya existe; no se toca la cuenta existente;
   - `invalid`: motivo en español.
2. Sin `dryRun`, crea los usuarios nuevos sin contraseña (mismas validaciones que
   `CreateUserHandler`) y emite su token de alta. `sendEmails` (por defecto `true`) envía el
   correo de alta. Si SMTP falla, el usuario queda creado y el Admin reenvía con el endpoint
   existente.

Límites:
- 5 MB;
- 10.000 usuarios;
- `format` y `version` obligatorios;
- correos normalizados con `User.NormalizeEmail`;
- un correo repetido en el archivo cuenta una sola vez.

## 39B. Archivo de campaña (`.otrpg`, ZIP)

**Exportar** (`GET /api/v1/campaigns/{id}/export`, Owner de la campaña o Admin). Contenido:

| Entrada | Qué lleva |
|---|---|
| `manifest.json` | `format: "opentrpg-campaign"`, `version: 1`, `systemId`, versión del servidor, `exportedAt`, paquetes de contenido activos `[{id, version, name}]`, recuentos |
| `campaign.json` | Datos del núcleo: campaña (nombre, descripción, zona horaria, avisos, opciones), miembros **sin correo** (`exportId`, `displayName`, `role`), personajes, objetos y plantillas de objeto, tiendas, botín, transacciones, lore y adjuntos, mapas, puntos y niebla, sesiones, mensajes secretos, documentos de la campaña |
| `system/<systemId>.json` | Lo que aporta el sistema (D&D 5e: reglas de campaña, datos de hoja, recursos, conjuros, overrides…) mediante un contrato nuevo `ICampaignArchiveContributor` (exportar e importar con un mapa de ids) |
| `files/<sha256>` | Imágenes de mapas, retratos, adjuntos de lore, documentos y máscaras de niebla, una vez por hash |

Lo que **no** viaja:
- usuarios, contraseñas y correos de los miembros;
- invitaciones y transferencias de propiedad pendientes;
- recordatorios (se regeneran) y RSVP (son de usuarios);
- solicitudes de cambio y de descanso **pendientes** (las resueltas sí, como historial);
- **paquetes de contenido**: son de cada instancia y pueden tener copyright. El manifiesto solo
  los nombra.

Los mensajes secretos viajan atados a su personaje: el remitente queda como "DM" y el
destinatario es quien tenga el personaje tras la reasignación.

**Importar** (`POST /api/v1/campaigns/import`, cualquier usuario autenticado que pueda crear
campañas; streaming, `multipart/form-data`), en dos pasos:

1. `?dryRun=true` devuelve una vista previa:
   - nombre, sistema y recuentos;
   - paquetes de contenido que faltan en este servidor, o que tienen otra versión;
   - tamaño;
   - avisos.
   Un sistema que este servidor no tiene da 400 ("Este servidor no tiene el sistema …").
2. La importación real crea una campaña **nueva**: nunca fusiona. Todos los ids son nuevos y las
   referencias se reescriben. El importador queda como Owner. Si faltan paquetes, la importación
   sigue con la opción explícita `allowMissingPacks=true`, y lo que dependa de ellos sale en
   `invalidChoices` con `code: "pack-disabled"`, como ya ocurre al desactivar un paquete.

**Personajes tras importar:**
- Todos quedan sin dueño (`OwnerUserId = null`), con `previousOwnerName` (el `displayName` de
  origen) solo como pista.
- La campaña muestra al Owner un aviso persistente: "N personajes sin asignar".
- Pantalla **Asignar personajes**: lista de personajes, cada uno con su antiguo jugador y un
  selector de miembro actual. Los miembros se invitan antes con el flujo normal.
- Asignar es una acción directa del Owner o DM (sin `ChangeRequest`) y notifica
  `character.updated`.

**Seguridad del ZIP** (todo con test):
- tamaño máximo configurable (`Import:MaxCampaignArchiveMb`, 512 por defecto);
- 20.000 entradas como máximo;
- tamaño descomprimido total y por entrada limitado, contra bombas zip;
- solo nombres esperados: sin `..`, rutas absolutas ni enlaces;
- se verifica el sha256 de cada archivo;
- tipos de imagen comprobados por la firma, no por la extensión;
- los JSON se leen con límites de profundidad y tamaño;
- todo se escribe en una transacción y, si falla, no queda nada a medias (los archivos ya
  guardados se limpian).

## App (Flutter)

- **Admin › Usuarios**:
  - "Exportar usuarios", con selector de campaña opcional; guarda o comparte el JSON;
  - "Importar usuarios": elige el archivo y muestra la vista previa (crear / omitir / inválidos,
    con motivo) con la casilla "Enviar los correos de alta", y luego confirma.
- **Campaña › Ajustes** (Owner/Admin): "Exportar campaña"; guarda o comparte el `.otrpg`, con
  progreso.
- **Inicio**: "Importar campaña"; elige el archivo, muestra la vista previa (recuentos, paquetes
  que faltan resaltados en dorado), confirma y abre la campaña nueva en "Asignar personajes".
- Sin red, todo deshabilitado como el resto de escrituras. Textos en español con tuteo neutro.
  Estilo: el de la fase 37 (un solo botón relleno por pantalla, tonales y tokens).

## Documentación

- ADR 0012 "Exportar e importar entre servidores": formato, qué viaja y qué no, por qué sin
  contraseñas, límites.
- `docs/export-import.md`: guía del operador.
- `deploy/README.md`: mención.
- Fila 39 en `docs/PLAN.md`.

## Pruebas

**Servidor:**
- La exportación de usuarios no contiene ni hash ni tokens (se inspecciona el JSON).
- Permisos: solo Admin en usuarios; solo Owner o Admin al exportar campaña.
- `dryRun` no escribe nada.
- Correos duplicados o existentes van a `skip`.
- Ida y vuelta de una campaña completa con todas las entidades y archivos: dos servidores de
  prueba (SQLite en memoria), comparando recuentos y referencias.
- Paquetes que faltan, con y sin `allowMissingPacks`.
- ZIP malicioso: ruta con `..`, bomba de compresión, hash que no coincide, imagen falsa. Cada caso
  da 400 y no deja nada creado.
- Personajes sin dueño tras importar y asignación por el Owner.
- Contrato del sistema: 5e exporta e importa sus datos y un sistema sin contribuidor no rompe nada.

**App:** vistas previas, asignación de personajes y botones deshabilitados sin red.

Todos los datos de prueba son ficticios (`@example.com`) y ningún paquete con copyright.
