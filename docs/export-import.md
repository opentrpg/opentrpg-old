# Exportar e importar entre servidores

Guía del operador para mudar usuarios y campañas de una instancia de OpenTRPG a otra. Las decisiones
están en [ADR 0012](ADR/0012-exportar-importar-entre-servidores.md).

## Usuarios

1. En el servidor de origen, como administrador: **Admin › Usuarios › Exportar usuarios**
   (todos o solo los miembros de una campaña). La app guarda `opentrpg-usuarios-AAAAMMDD.json`.
   API: `GET /api/v1/admin/users/export[?campaignId=…]`.
2. En el destino, como administrador: **Importar usuarios**, elige el JSON y revisa la vista previa:
   - *Se crearán*: cuentas nuevas;
   - *Se omiten*: el correo ya existe (no se modifica) o está repetido en el archivo;
   - *No válidos*: con el motivo.
3. Marca o desmarca **Enviar los correos de alta** y confirma. Cada persona elige su contraseña con el
   correo. Si el SMTP falla, las cuentas quedan creadas: reenvía el correo desde la lista
   ("Reenviar correo de alta"). Las cuentas inactivas no reciben correo hasta que las actives.

El archivo **no contiene contraseñas ni tokens**; aun así lleva correos: trátalo como dato personal y
bórralo después de importarlo. Límites: 5 MB y 10.000 usuarios.

## Campañas

1. Importa antes en el destino los **paquetes de contenido** que use la campaña (no viajan en el
   archivo; el manifiesto solo los nombra).
2. En el origen, el propietario de la campaña (o un administrador): **Campaña › Ajustes › Exportar
   campaña**. La app descarga el `.otrpg` con su progreso y lo guarda o comparte.
   API: `GET /api/v1/campaigns/{id}/export`.
3. En el destino, cualquier usuario activo: **Inicio › Importar campaña**, elige el `.otrpg`. La vista
   previa muestra recuentos, tamaño, avisos y los paquetes que faltan (en dorado). Si faltan, puedes
   importarla igualmente: lo elegido de esos paquetes aparece como inválido para sustituirlo y sus
   objetos quedan como objetos hechos a mano con su nombre.
   API: `POST /api/v1/campaigns/import?dryRun=true` y después sin `dryRun` (y
   `allowMissingPacks=true` si hace falta), `multipart/form-data` con el campo `file`.
4. Se crea una **campaña nueva** de quien importa. Invita a los jugadores con el flujo normal y abre
   **Asignar personajes** (también desde el aviso "N personajes sin asignar"): cada personaje muestra
   quién lo llevaba y un selector de jugador. Al asignarlo, sus mensajes secretos pasan al jugador.

### Qué viaja

Campaña y ajustes, personajes con su hoja del sistema, inventarios, objetos propios (homebrew),
tiendas, alijo, transacciones, lore con adjuntos, mapas con puntos y niebla, sesiones (con resumen),
mensajes secretos, documentos recomendados, solicitudes de cambio y de descanso **resueltas** y los
ficheros que usan.

### Qué no viaja

Usuarios, contraseñas y correos; invitaciones y transferencias de propiedad; recordatorios (se
regeneran) y RSVP; solicitudes pendientes; el contenido de los paquetes de contenido. Un documento de
la biblioteca que no exista ya en el destino solo se importa si quien importa es administrador.

### Límites

| Variable | Por defecto | Qué limita |
|---|---|---|
| `Import__MaxCampaignArchiveMb` | 512 | tamaño del `.otrpg` subido |
| `Import__MaxCampaignArchiveUncompressedMb` | 2048 | total de sus entradas descomprimidas |
| `Import__MaxCampaignArchiveJsonMb` | 64 | cada JSON descomprimido |
| `FileStorage__MaxUploadMegabytes` | 200 | cada fichero del archivo |

El reverse proxy debe aceptar cuerpos del tamaño del archivo (`client_max_body_size` en nginx) en
`/api/v1/campaigns/import`.

Un archivo dañado o manipulado (rutas fuera del archivo, enlaces, bomba de compresión, hash que no
coincide, imagen falsa, referencias rotas) se rechaza con 400 y su motivo, sin crear nada.
