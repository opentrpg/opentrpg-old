# Fase 47 — Mesa de PC, hoja ancha, tienda y niebla en Mapas

Contrato de la fase. Mejoras de uso para el DM en la computadora y para el jugador en la hoja, sin
cambiar la estética: solo los tokens del tema, el dorado solo para el turno y las decisiones.
Se entrega por etapas, cada una con sus tests y un commit propio. Android y las pantallas angostas
no cambian salvo donde se dice.

## Etapa 1: barra vertical de herramientas en la Mesa

- La rueda (`ToolWheelButton`) se reemplaza por `ToolRail`
  (`app/packages/dnd5e/lib/encounter/ui/tool_rail.dart`): una isla angosta sobre el borde izquierdo
  del mapa, abajo (donde las islas del mapa dejan lugar), con el estilo de las islas
  (`TableIsland`, que el mapa comparte). Un botón redondo de 44 px por herramienta (Iniciativa,
  Personajes, Documentos, PNJ rápido); las abiertas con anillo arcano; tooltip "Nombre · tecla".
- Un clic abre la ventana al frente; si está abierta detrás de otra, la trae al frente; si ya está
  al frente, la cierra. La isla se pliega en un botón.
- Atajos (solo en pantallas anchas): I Iniciativa, P Personajes, D Documentos, G PNJ rápido; Esc
  cierra la hoja abierta o, si no hay, la ventana al frente con foco (un clic en el mapa le quita
  el foco). Tirar la iniciativa pasa a Mayús+I (en pantallas angostas I sigue tirando). No se
  disparan mientras se escribe en un campo y aparecen en la hoja de atajos ("Ventanas de la mesa").
- Las ventanas abren lejos de las islas: el mapa informa dónde quedaron sus islas
  (`TableIslands`, `TableIslandsLayout`) y el marco del combate calcula los lugares por defecto
  (Iniciativa bajo el selector de mapas, Documentos bajo "Ver como jugadores", todas por encima de
  la barra inferior y a la derecha de la barra de herramientas).

## Etapa 2: ventanas flotantes

- Chinche en el encabezado (junto a "?" y la X): fijada guarda posición, tamaño y que estaba
  abierta, por campaña, en preferencias locales (`table.<campaña>.window.<herramienta>`); en la
  próxima sesión se abre sola ahí. Fijada se puede seguir arrastrando y el lugar nuevo se guarda.
  Sin fijar no se recuerda. Fijada, rellena en arcano; tooltip "Fijar aquí" / "Soltar".
- Las ventanas como capa elevada: cuerpo `stone`, encabezado `stoneRaised`, sombra de elevación y
  borde arcano tenue en la que tiene el foco.
- "?" en cada ventana: una tarjeta corta de la herramienta (para qué sirve, qué hace cada botón,
  sus atajos). "?" al pie de la barra: "Herramientas de la mesa", la hoja de atajos unificada (las
  herramientas con su tecla y los atajos del mapa). La primera vez que el DM abre la mesa en la PC
  ese "?" se resalta una vez (`table.helpSeen`).

## Etapa 3: hoja del personaje en PC ancha

- Pestaña Combate en dos columnas: a la izquierda fijos la vida, Daño · cantidad · Curar y los
  estados; a la derecha Acciones/Conjuros/Recursos/Estado/Más.
- Daño, número y Curar en un bloque compacto (~360 px) con botones sólidos de buen contraste.
- Espacios de conjuro: rombos al lado de "Nivel N" y el contador más grande; en PC "Clic para gastar
  un espacio; clic derecho para recuperarlo" (con clic derecho); en el teléfono el texto de siempre.
- Una sola tarjeta por clase (el libro de hechizos no es tarjeta dentro de tarjeta); "Disponibles
  ahora" (filtro) y "Preparar conjuros" (acción) se ven distintos.

## Etapa 4: tienda

- Selector de plantillas de "Añadir a la tienda" con chips combinables: categoría, rareza (si es
  mágico), subcategoría según la categoría, orden por nombre o precio; precio en cada fila;
  contador de resultados y "Limpiar filtros". El servidor ordena por precio cuando se le pide.
- Los objetos mágicos del SRD salen en español (cambia ADR 0013 para ellos): glosario y búsqueda
  por nombre en español o en inglés; el original atenuado en el detalle.

## Etapa 5: niebla en la pantalla Mapas

- Solo DM: botón "Niebla" junto a "Ver como jugadores" que abre ahí mismo el pincel de
  Cubrir/Revelar con Deshacer (`FogBrush`). Se guarda en el servidor (PUT /fog) como en la Mesa;
  los jugadores lo ven tapado y no pueden despejarlo.
- Hecho: botón `map-fog-mode`; la barra `map-fog-bar` (Cubrir/Revelar, tamaño del pincel,
  Deshacer, estado del guardado y "Listo") se acomoda en dos líneas en el teléfono. Un dedo pinta
  y dos siguen haciendo zoom; mientras se pinta no se mueven ni se agregan pines. "Ver como
  jugadores" y "Listo" cierran el pincel y guardan lo pendiente. El trazo usa
  `FogBrush.paintSegment`, compartido con la Mesa.
