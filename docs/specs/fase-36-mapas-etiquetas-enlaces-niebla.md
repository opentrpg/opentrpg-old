# Fase 36 — Mapas: etiquetas, enlaces entre mapas y niebla de guerra (servidor + app)

Contrato de la fase. Origen: la parte de servidor de una contribución externa (cliente de escritorio
en Rust, no integrado). Se rescatan sus cambios de servidor y se corrigen los problemas de la
revisión: la niebla no ocultaba nada a los jugadores, los mapas no emitían eventos en tiempo real
(ADR 0006) y el enlace entre mapas filtraba ids de mapas solo para el DM.

## Alcance

1. **Etiqueta con posición propia** (`MapPin.LabelOffsetX/Y`, migración `AddMapPinLabelOffset`).
2. **Punto que lleva a otro mapa** (`MapPin.LinkedMapId`, migración `AddMapPinLinkedMap`): el mapa
   enlazado debe ser de la misma campaña; al borrarlo, el enlace queda en `null`.
3. **Niebla de guerra** (`MapFog`, `Map.FogRevision`, migración `AddMapFog`):
   `GET/PUT/DELETE /maps/{id}/fog`, ETag con la revisión, tope de 2 MB, máximo 4096 px por lado,
   PUT/DELETE solo DM/Owner.
4. **Tiempo real** para mapas y niebla.
5. **App Android**: dibuja la niebla, respeta la posición de la etiqueta, abre el mapa enlazado y se
   refresca con los eventos.

Fuera de alcance: el cliente de escritorio, las fichas sobre el mapa, la iniciativa y las imágenes
para la mesa (estado que el escritorio guardaba solo en local).

## Contrato

### Niebla

- Formato: **PNG en escala de grises de 8 bits** (tipo de color 0, profundidad 8, sin entrelazado).
  0 = revelado, 255 = cubierto. Su proporción debe coincidir con la del mapa (tolerancia del 2 %).
  Cualquier otro formato → 400 con mensaje en español.
- El servidor decodifica la máscara sin dependencias nuevas de terceros (zlib de
  `System.IO.Compression` y los filtros PNG), para validarla y para el punto siguiente.
- **Los jugadores no reciben lo que la niebla tapa**: en la lectura del mapa por un Player se omiten
  los puntos cuya posición queda bajo la niebla (cobertura ≥ 140 sobre 255 en el píxel
  correspondiente). El DM recibe todos los puntos.
- La imagen base del mapa no se recorta: la app la cubre al dibujar. Es un límite aceptado (mesa
  presencial entre amigos) y se documenta en la ADR.
- `PUT` acepta `If-Match` con el ETag de la revisión: si no coincide → 412. Sin `If-Match`, gana la
  última escritura (compatibilidad).

### Enlaces

- En la respuesta para un Player, `linkedMapId` es `null` cuando el mapa enlazado no es visible para
  jugadores.

### Eventos (`ICampaignNotifier`, solo ids)

- `map.updated` (`EntityId` = mapa): al crear, editar o borrar un mapa o cualquiera de sus puntos
  (incluidas etiquetas y enlaces).
- `map.fog.updated` (`EntityId` = mapa): al hacer PUT o DELETE de la niebla.
- Si el mapa solo es visible para el DM, el evento se envía solo a los DM/Owner (`NotifyUserAsync`
  por cada uno); si no, a toda la campaña.

### App (`app/packages/core/lib/features/maps`)

- El visor pide la niebla (`GET /maps/{id}/fog`, con ETag para la caché) y la dibuja encima de la
  imagen: opaca para el Player y semitransparente para el DM, con un conmutador "Ver como
  jugadores". Sin niebla (404), no dibuja nada.
- Las etiquetas se dibujan desplazadas según `labelOffsetX/Y`.
- Tocar un punto con enlace ofrece "Abrir mapa" y navega al mapa enlazado.
- El visor y la lista de mapas se suscriben a `map.updated` y `map.fog.updated` y vuelven a pedir
  por HTTP (mismo patrón que el resto de eventos).
- Sin red, solo lectura, como el resto de la app. Ningún color fijo fuera de los tokens.

## Pruebas

- Servidor (`OpenTrpg.Core.Api.Tests`): formato de la máscara (escala de grises sí, RGBA no,
  proporción incorrecta no), `If-Match` → 412, puntos bajo la niebla ocultos al Player y visibles al
  DM, `linkedMapId` oculto al Player, eventos emitidos (y solo a los DM para mapas solo del DM),
  permisos.
- App (`app/test`): la niebla se dibuja para el Player, el enlace navega y un evento `map.updated`
  provoca una nueva petición.

## Documentación

- ADR 0011 "Niebla de guerra en el servidor": formato, qué oculta y qué no, eventos.
- Fila 36 en el plan de `docs/PLAN.md`. CLAUDE.md no cambia salvo que aparezca una decisión nueva.
