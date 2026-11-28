# Fase 46 — Interfaz de PC: barra lateral y pestañas

Contrato de la fase. En la computadora la app deja de verse como un teléfono estirado: una barra
lateral con los lugares de la app y de la campaña en uso, y pestañas sobre las páginas, como un
navegador o un editor. Android no cambia. Se entrega por etapas, cada una con sus tests y un commit
propio; el usuario revisa cada etapa antes de la siguiente.

## Etapa 1: el armazón

- Detección: `desktopUiProvider` (falso por defecto); el anfitrión `opentrpg_desktop` lo enciende.
  Con la sesión iniciada, `DesktopGate` (en el `builder` de `OpenTrpgApp`) cambia el router de la
  app por `DesktopShell`; sin sesión (servidor, ingreso) sigue el router de siempre.
- Una pestaña = un router propio (`createAppRouter`, la misma fábrica que usa `routerProvider`,
  con las mismas rutas y redirecciones), así cada pestaña conserva su navegación y el estado de sus
  páginas (la cámara del mapa, el combate, el scroll). Las pestañas ocultas no animan
  (`TickerMode`) y su foco vuelve cuando vuelven delante (un `FocusScope` por pestaña): las teclas
  de la mesa siguen andando al volver.
- Estado (`DesktopWorkspace`, `desktopWorkspaceProvider(userId)`): pestañas, la de delante, la
  campaña de la barra lateral y si está plegada; se guarda en `shared_preferences` por usuario
  (`desktop.<userId>.workspace`) y se recupera al abrir. Cerrar la última deja Campañas.
- Barra lateral: Campañas (con las invitaciones), la campaña en uso con su selector, su vista del
  rol ("Mesa del DM" o "Mi sesión") y sus secciones (Personajes, Lore, Mapas, Sesiones, Diario,
  Miembros, Tiendas, Documentos, Contenido, Ajustes); después Compendio (el de la campaña si hay
  una), Dados y Biblioteca; abajo el perfil y "Plegar la barra". Marca el lugar de la pestaña de
  delante con un fondo teñido. Un clic abre en la pestaña de delante; Ctrl + clic, el botón del
  medio o "Abrir en una pestaña nueva" (clic derecho), en una nueva.
- Pestañas: icono y nombre del lugar (el del mapa, la entrada, el personaje o la campaña cuando
  cargan); la de delante se une a la barra de su página. Clic derecho: Duplicar, Cerrar las demás,
  Cerrar; el botón del medio cierra.
- Teclas: Ctrl+T pestaña nueva, Ctrl+W cerrarla, Ctrl+Tab y Ctrl+Mayús+Tab recorrerlas, Ctrl+1…9
  ir a una (Ctrl+9 la última), Ctrl+B plegar la barra.
- Dentro de una pestaña las páginas pierden la navegación del teléfono: sin barra inferior ni riel
  en `AppShell` y en la campaña, sin la flecha a Campañas.
- `openLocation(context, location, newTab:)` y `DesktopShellScope` dejan a las páginas abrir algo
  en una pestaña nueva (lo usan las etapas siguientes: menú contextual de la fase 45, hojas).
- La actualización disponible se ofrece sobre la pestaña de delante (`UpdateGate.frontNavigator`).
- "Mesa" (solo DM, `/campaigns/:id/table`, `CampaignTablePage`): la mesa de mapas con el
  proyector, directo, sin pasar por el combate; abre el mapa que mostró por última vez en esta
  campaña (`maps.<id>.table` en `shared_preferences`) o el primero, y sin mapas lleva a Mapas.
  Mapas sigue siendo el lugar de subir mapas y editar qué ven los jugadores (lista y visor con
  la niebla, sin combate). "Combate" de la Mesa del DM lleva a la Mesa.
- Con el mapa en vivo en la mesa, la TV sigue el zoom y el paneo del DM al instante (rueda,
  pellizco, touchpad o teclas; `ProjectorOutput.reframe`, a lo sumo cada 40 ms, sin reenviar
  imagen ni niebla). Con otro mapa abierto, el zoom es solo del DM; L sigue llevando un mapa nuevo. Sin nadie peleando la mesa no muestra nada del combate (ni el panel ni su botón; el
  título dice "Mesa"): "Empezar combate" suma al grupo y abre la iniciativa.

## Etapa 2: rueda de herramientas de la Mesa

- La iniciativa deja de ser una columna fija a la izquierda del mapa. En su lugar, la barra del
  combate lleva a la izquierda una **rueda de herramientas** (`ToolWheelButton`, icono del
  engranaje): al tocarla, el engranaje baja al mapa y abre un anillo con las herramientas
  repartidas alrededor (la primera arriba), cada una con su nombre por fuera, marcadas las que ya
  están abiertas; un clic afuera o Esc la cierra. Elegir una abre su
  ventana delante, o la cierra si estaba abierta.
- Cada herramienta vive en una **ventana flotante** sobre el mapa (`FloatingPanel`, núcleo):
  cabecera con icono, título y cerrar; se arrastra por la cabecera, se redimensiona por la
  esquina, sube delante al tocarla y nunca sale del área del mapa. El mapa ocupa todo el ancho
  (menos la hoja de la derecha, que no cambia).
- Herramientas de esta etapa: **Iniciativa** (la columna de siempre, abierta al empezar combate o
  si ya hay uno) y **Personajes** (los de la campaña: jugadores primero, después los PNJ, con
  clase, nivel y PG; clic abre la hoja en una pestaña nueva y "+" suma al combate a quien no
  está). Sigue el generador rápido de PNJ.
- **Documentos** (`LibraryDocumentsPanel`, núcleo): los PDF de la biblioteca, primero los que el
  DM recomienda para la campaña, con buscador. Elegido uno, el PDF (`LibraryPdfView`, el mismo
  lector de la página de la biblioteca: local si está descargado, si no desde el servidor, en la
  última página leída) con su barra: volver a la lista, página anterior y siguiente, "N / total"
  (un clic pide la página y salta), alejar y acercar (desde 480 dp de ancho) y "Abrir en una
  pestaña". Cerrar y abrir la ventana vuelve al mismo PDF.
- **Buscar en un PDF** (`LibraryPdfView`, en la ventana de Documentos y en la página de la
  biblioteca): Ctrl+F con el foco en el documento (basta un clic en la página) o la lupa de la
  esquina abren una barra: busca las palabras sin mirar mayúsculas ni tildes (la ñ sigue aparte;
  una frase se encuentra aunque el PDF corte la línea), resalta las coincidencias y dice
  "N / total". Enter o la flecha abajo van a la siguiente, Shift+Enter o la flecha arriba a la
  anterior, Esc cierra y borra el resaltado. El patrón sale de `libraryPdfSearchPattern`
  (`library_pdf_search_test.dart`).
- El título de la barra ("Combate", o el de la página sin combate) va centrado, como en las demás
  páginas. En pantallas anchas la rueda no está en la barra: flota sobre el mapa en la esquina
  inferior izquierda (la que dejan libre las islas del mapa), por encima de las ventanas, que
  por defecto le dejan ese lugar; el anillo se abre hacia el centro.
- En pantallas anchas la barra del combate queda con el título; la ventana de
  Iniciativa lleva arriba la ronda (o cuántas iniciativas faltan), Turno anterior y
  Primer/Siguiente turno, y sin nadie en combate su botón es Empezar combate (las teclas T y
  Mayús+T siguen igual).
- **PNJ rápido** (`NpcGeneratorWindow`, cuarta herramienta de la rueda): inventa a la vez un
  nombre y una raza (entre las de la campaña, `racesProvider`, con su nombre en español); el dado
  ("Otro") hace otro par y, con el candado de la raza puesto, solo otro nombre. Los dos se cambian
  a mano. "Guardar" (deshabilitado sin red) crea un PNJ sin dueño con ese nombre y le pone la raza
  por el mismo camino que el asistente (`patchSheet`); avisa "Guardado: <nombre>" con "Abrir hoja"
  (pestaña nueva), refresca Personajes y deja listo el siguiente. Clase, lugar y el resto se
  completan después en la hoja. Los nombres salen de sílabas propias por raza
  (`encounter/domain/npc_names.dart`, `NpcNameGenerator` con `Random` inyectable; las razas de
  paquetes usan una tabla genérica), sin nombres de personas reales ni de mundos publicados
  (`npc_names_test.dart`).
- En pantallas estrechas (menos de 900 dp) y en Android no cambia nada: la iniciativa sigue
  ocupando el lugar del mapa con su botón.

## Etapas siguientes (una sección por vez)

Mesa (hojas del combate en pestañas y ventanas flotantes dentro de la app, menú contextual de la
fase 45), Personajes, Lore, Mapas, Sesiones y Diario, Perfil y Ajustes: cada una rediseñada para
mouse y teclado (listas densas, detalle al lado, clic derecho, atajos), sin cambiar la estética.

## Verificación

- `app/test/desktop_workspace_test.dart` (abrir, cerrar, cerrar las demás, reordenar, guardar y
  recuperar por usuario).
- `desktop/test/desktop_shell_test.dart` (sin barras del teléfono, clic / Ctrl + clic / botón del
  medio / clic derecho, teclas, secciones de la campaña, plegar) y en
  `map_table_combat_test.dart` las teclas de la mesa al volver a su pestaña, la rueda (abrir y
  cerrar Iniciativa y Personajes, sumar un PNJ desde Personajes; PNJ rápido: generar, cambiar la
  raza, guardar y el candado de la raza; las cuatro etiquetas del anillo sin pisarse; Documentos con los recomendados
  primero, buscar, abrir uno, buscar en él con la lupa y Ctrl+F, volver a él tras cerrar la
  ventana) y arrastrar una ventana sin
  que salga del mapa.
