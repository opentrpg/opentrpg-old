# Fase 45 — Combate del DM: iniciativa, vida, actitud, fotos y hojas

Contrato de la fase. El DM dirige el combate desde el escritorio (o una tablet): la iniciativa a
la izquierda y las hojas de los combatientes al lado. Se entrega en cinco partes, en este orden;
cada una con sus tests y un commit propio.

## 0. Base: el combate en curso vive en el servidor

- Entidad `Dnd5eEncounter` (una por campaña, clave `CampaignId`): ronda, turno
  (`ActiveCombatantId`) y combatientes (`Dnd5eEncounterCombatants`). Migración `AddEncounters`.
- Un combatiente es un **personaje** de la campaña (jugador o PNJ; sus PG siguen en su hoja) o una
  **criatura** del compendio de la campaña (`IBeastCatalog`, incluye las de los paquetes), que
  guarda aquí su CA y sus PG (llenos al entrar). Criaturas repetidas se numeran ("Goblin 2").
- Orden de turno: iniciativa mayor primero (sin tirar, al final), luego el bonificador, luego el
  orden de entrada. "Siguiente turno" tras el último empieza otra ronda; "Turno anterior" vuelve.
- Rutas bajo `/api/v1/systems/dnd5e/campaigns/{id}/encounter` (solo DM/Owner): `GET`, `DELETE`
  (vaciar), `POST /end` (terminar), `POST /combatants` (`{ party: true }` suma de una vez a los
  personajes de jugadores que faltan), `PATCH|DELETE /combatants/{id}`, `POST /turn`,
  `POST /hit-points`. Evento `encounter.updated` (solo ids, ADR 0006).
- Empezar y terminar, como en el primer cliente de escritorio: "Empezar combate" trae al grupo
  entero; "Terminar combate" saca a las criaturas y a los PNJ que no son aliados y deja al resto
  sin iniciativa, en la ronda 1 y sin turno, listo para el próximo.
- Escritorio: el combate se dirige **sobre la mesa de mapas** (`MapWorkbench`), con el mapa en
  el medio y todas sus herramientas (islas, niebla, pines, "Llevar a la mesa", pausa). El núcleo
  no conoce 5e: `GameSystemUi.mapTable` envuelve la mesa, y 5e pone alrededor el marco del
  combate (`EncounterFrame`): arriba la barra con la ronda, el turno, "Turno anterior" y
  "Siguiente turno" ("Primer turno" antes de empezar; sin combate, "Empezar combate"; el título
  dice "Mapas" mientras nadie pelea); a la izquierda la iniciativa (se pliega desde la barra;
  empieza abierta si hay combate), con "Tirar iniciativa" (d20 + bonificador a los monstruos y
  PNJ sin iniciativa: los jugadores tiran sus dados en la mesa y el DM escribe el número en su
  fila; antes del primer turno la barra dice cuántas faltan) y "Terminar combate" siempre a la
  vista; a la derecha la hoja del combatiente elegido ("Sacar del combate" pide confirmación).
  Iniciativa y hoja tienen el mismo ancho (360 dp). Nada de esto llega a la TV o al proyector:
  solo "Llevar a la mesa".
- Teclas del combate, también en la hoja de atajos de la mesa ("?" o F1): `T` siguiente turno,
  `Mayús+T` turno anterior, `I` tirar iniciativa, `Esc` cerrar la hoja; no hacen nada mientras se
  escribe. Las de la mesa viven dentro del marco, así que las que la mesa no usa le llegan.
- Mesa estrecha (mapa de menos de 680 dp, una laptop con iniciativa y hoja abiertas): las islas
  de arriba comparten el ancho, la lista de mapas se pliega (un botón la abre; buscar la deja
  abierta), las herramientas quedan solo con iconos y el cartel "En vivo" se esconde (lo dice
  la isla de la mesa). La ruta termina en el mapa abierto.
- La hoja de una criatura no repite lo que ya dice su cabecera (tipo, CA, PG y velocidad a pie);
  tamaños y subtipos en español (glosario, `creatureSubtypes`); la velocidad en pies.
- La mesa (ventana aparte, `MultiWindowProjectorOutput`): escucha su canal en modo
  unidireccional (en bidireccional desktop_multi_window solo comunica dos motores emparejados y
  la ventana del DM no se registra) y el DM reintenta mientras la ventana arranca. Con varias
  pantallas, un script de KWin por D-Bus la manda a la otra y a pantalla completa; con una sola
  no hace nada. La niebla y los puntos del mapa que está en la mesa llegan en vivo
  (`TableProjectorController.refresh`); el encuadre cambia solo con L.
- Mapas jerárquicos (`MapTree`, como el primer cliente): el árbol sale de los puntos que llevan
  a otro mapa; un punto de "volver" no lo da vuelta y en un ciclo la raíz es el mapa que alcanza
  a más. La isla de mapas los lista en árbol, con la ruta del mapa abierto arriba (se toca para
  subir). Clic derecho o pulsación larga: "¿De qué mapa cuelga?" (automático, arriba de todo u
  otro mapa que no esté debajo), guardado en el dispositivo. Al final del mismo menú, "Ocultar a
  los jugadores" o "Mostrar a los jugadores" cambia la visibilidad del mapa en el servidor, tras
  una advertencia que se puede cancelar (`map_table_test.dart`).
- El botón "Combate" de la Mesa del DM (desde 840 dp) abre la mesa de mapas con el primer mapa
  de la campaña; sin mapas, la página `/campaigns/:id/encounter` con el mismo marco y un aviso en
  el medio. En la iniciativa: "+ Monstruo" (buscador del compendio, con cantidad), "+ PNJ" y
  "+ Personaje".

## 1. Vida con reglas 5e (pedido 5)

- Campo "Cambio de vida": `-7` daño, `+5` curación, `t8` temporales; Enter aplica. Un número sin
  signo necesita un botón (Daño, Curar, Temporal).
- Reglas, aplicadas en el servidor para criaturas y personajes: el daño consume primero los
  temporales; los temporales **no se acumulan** (queda el mayor, `grantTemporaryHitPoints`); la
  curación no los restaura; los PG quedan entre 0 y el máximo. A 0 PG: "Muerto" (criatura) o
  "Inconsciente" (personaje).
- Historial de la sesión con "Deshacer último cambio" (valores exactos, `setHitPointsCurrent` y
  `setTemporaryHitPoints`).
- Varios combatientes con Ctrl o Mayús + clic: un solo cambio para todos, en una escritura.

## 2. Actitud (pedido 2)

- Aliado, Neutral o Enemigo. Por defecto: criaturas Enemigo, PNJ Neutral, personajes de jugador
  Aliado (estos no se cambian). Se cambia en cualquier momento desde la hoja.
- Código de color con tokens (Aliado `moss`, Neutral `boneMuted`, Enemigo `blood`), siempre con
  la palabra al lado; el aro del retrato toma el color.
- Filtro por actitud: una fila de cuatro segmentos del mismo ancho (Todos, Aliados, Neutrales,
  Enemigos), cada uno con su número sobre la palabra; uno sin nadie queda visible y apagado.

## 3. Foto de perfil (pedido 3)

- Subir una imagen, recortarla a cuadrado y comprimirla (JPEG de 256 px) en el cliente.
- Se guarda como fichero `Portrait` de la campaña (sin `characterId`: solo el DM) y se asigna al
  combatiente (`portraitFileId`). Sin foto propia, el combatiente usa el retrato del personaje;
  sin ninguno, sus iniciales.
- Se ve en la hoja, la pestaña y la iniciativa.

## 4. Menú contextual (pedido 1)

- Clic derecho o pulsación larga sobre cualquier combatiente: "Ver hoja", "Abrir en ventana
  flotante", "Daño / curación…" y la actitud con radio.

## 5. Hojas abiertas como pestañas (pedido 4)

- Riel a la derecha con las hojas abiertas (foto y nombre). Clic: la hoja se despliega acoplada.
  Arrastrar: ventana flotante dentro de la app, movible y redimensionable, con orden de capas y
  botón para volver a acoplar.
- Las posiciones se guardan en local (preferencias del puesto, ADR 0014).

## Pruebas

- Servidor: `EncounterEndpointsTests` (permisos, orden y rondas, reglas de PG de criaturas y
  personajes, actitud, iniciativa, foto, vaciar, grupo de una vez y terminar dejando al grupo).
- Cliente: `encounter_test.dart` (lectura del campo, reglas, daño y deshacer, varios a la vez,
  turnos, estado vacío, empezar con el grupo, tirar iniciativa solo de monstruos y PNJ, teclas,
  sacar con confirmación, terminar, actitud),
  `map_tree_test.dart` (las reglas del árbol) y, en el escritorio, `map_table_combat_test.dart`
  (iniciativa y hoja a los lados del mapa, `L` sigue llevando solo el mapa, iniciativa plegada
  sin combate, atajos del combate en la hoja de atajos, islas sin pisarse a 1280×800), `map_table_test.dart` (contenido en vivo y encuadre solo con L; árbol, ruta y
  padre elegido a mano) y `projector_test.dart` (contenido en vivo en la ventana de la mesa).
