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
  (terminar), `POST /combatants`, `PATCH|DELETE /combatants/{id}`, `POST /turn`,
  `POST /hit-points`. Evento `encounter.updated` (solo ids, ADR 0006).
- Escritorio: el combate se dirige **sobre la mesa de mapas** (`MapWorkbench`), con el mapa en
  el medio y todas sus herramientas (islas, niebla, pines, "Llevar a la mesa", pausa). El núcleo
  no conoce 5e: `GameSystemUi.mapTable` envuelve la mesa, y 5e pone alrededor el marco del
  combate (`EncounterFrame`): arriba la barra con la ronda, el turno, "Turno anterior",
  "Siguiente turno" y el menú ("Tirar iniciativa de los monstruos", "Terminar combate"); a la
  izquierda la iniciativa (se pliega desde la barra; empieza abierta si hay combate); a la
  derecha la hoja del combatiente elegido. Iniciativa y hoja tienen el mismo ancho (360 dp).
  Nada de esto llega a la TV o al proyector: solo "Llevar a la mesa".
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
  personajes, actitud, iniciativa, foto, terminar).
- Cliente: `encounter_test.dart` (lectura del campo, reglas, daño y deshacer, varios a la vez,
  turnos, estado vacío, actitud) y, en el escritorio, `map_table_combat_test.dart` (iniciativa y
  hoja a los lados del mapa, `L` sigue llevando solo el mapa, iniciativa plegada sin combate).
