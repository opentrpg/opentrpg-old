# ADR 0011 — Niebla de guerra en el servidor

**Estado**: aceptado (2026-11-21). Fase 36 (`docs/specs/fase-36-mapas-etiquetas-enlaces-niebla.md`).

## Contexto

Una contribución externa trajo la niebla de guerra de los mapas: el DM pinta qué zonas siguen
ocultas y el servidor guarda la máscara. En esa versión la niebla solo se guardaba: el servidor
enviaba a los jugadores todos los puntos del mapa, incluso los que estaban bajo la niebla, y los
cambios no llegaban en tiempo real. Hay que decidir el formato de la máscara, qué oculta de verdad
el servidor y cómo se entera la app.

## Decisión

- **Formato**: una máscara por mapa (`MapFog`, tabla `MapFogs`), **PNG en escala de grises de 8 bits**
  (tipo de color 0, profundidad 8, sin entrelazado) estirado sobre toda la imagen del mapa.
  0 = revelado, 255 = cubierto. Su proporción debe ser la del mapa (±2 %), como mucho 4096 px por
  lado y 2 MB. Cualquier otra cosa → 400 en el campo `fog` con mensaje en español.
- El servidor **decodifica** la máscara sin dependencias nuevas: zlib de `System.IO.Compression` y
  los cinco filtros de fila del PNG (`FogMask`). La app usa el mismo decodificador (zlib de
  `dart:io`) para la vista "Ver como jugadores" del DM.
- **Qué oculta**: en `GET /maps/{id}` un Player no recibe los puntos cuya posición (relativa, 0..1)
  cae en un píxel con cobertura **≥ 140**. El DM recibe todos. `linkedMapId` es `null` para el Player
  cuando el mapa enlazado no es visible para jugadores, así no se filtran ids de mapas del DM.
- **Qué no oculta**: la imagen base del mapa no se recorta; la app la cubre al dibujar la máscara
  (opaca para el Player, semitransparente para el DM). Un jugador con conocimientos podría descargar
  la imagen completa. Es un límite aceptado para una mesa presencial entre amigos; recortar o
  componer la imagen en el servidor necesitaría una biblioteca de imagen y se descarta por ahora.
- **Revisiones**: `Map.FogRevision` crece en cada cambio y nunca vuelve atrás; `fogVersion` en los
  DTO es esa revisión, o `null` sin niebla. `GET /maps/{id}/fog` lleva `ETag: "fog-{revisión}"`
  (304 con `If-None-Match`). `PUT` acepta `If-Match`: si no coincide con la revisión actual → **412**
  y no cambia nada (`*` solo coincide si hay niebla); sin `If-Match` gana la última escritura.
  `PUT` y `DELETE` solo para DM/Owner.
- **Eventos** (ADR 0006, solo ids, `EntityId` = mapa): `map.updated` al crear, editar o borrar un
  mapa o cualquiera de sus puntos (etiquetas y enlaces incluidos) y `map.fog.updated` en `PUT` y
  `DELETE` de la niebla. Si los jugadores no pueden ver el cambio (mapa solo del DM, o punto solo del
  DM antes y después), el evento va solo a los DM y al Owner (`NotifyUserAsync` por cada uno); si no,
  a toda la campaña. Un cambio de visibilidad del mapa avisa a toda la campaña, para que los
  jugadores dejen de verlo o lo vean aparecer.
- **App**: con `map.updated` vuelve a pedir la lista y los mapas abiertos; con `map.fog.updated`,
  la lista y ese mapa, cuya nueva `fogVersion` hace pedir la máscara de nuevo. La última máscara se
  guarda en disco con su ETag para revalidarla y para verla sin red (solo lectura).

## Consecuencias

- Leer un mapa con niebla como Player decodifica la máscara en cada petición (hasta 16 Mpx); es
  aceptable para una instancia doméstica y evita guardar otra copia derivada.
- Si el DM cambia la imagen del mapa por otra de distinta proporción, la máscara se sigue estirando
  sobre ella hasta que la vuelva a guardar.
- La posición de la etiqueta (`labelOffsetX/Y`) y el enlace (`linkedMapId`) viajan en el punto; borrar
  el mapa destino deja el enlace en `null`.
