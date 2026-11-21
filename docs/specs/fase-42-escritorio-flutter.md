# Fase 42 — Cliente de escritorio en Flutter para el DM (contrato y primera entrega)

Contrato de la fase. Viene de la revisión de la contribución en Rust/egui, que no se integró.
Motivos:
- tercer lenguaje con DTOs y lógica 5e duplicados;
- tema copiado a mano con más de 30 colores fijos;
- polling en lugar de SignalR;
- `http://` por defecto, sin CA propia;
- estado de campaña guardado solo en local;
- un único parche de 1,2 MB.

Su servidor se rescató en la fase 36. De su UX se conservan como referencia las tres buenas ideas:
**islas flotantes sobre el mapa**, **proyector con "Llevar a la mesa"** y **pincel de niebla**.

## Decisión (ADR nuevo, con el siguiente número libre)

- El escritorio es **otro anfitrión Flutter del mismo workspace**: `desktop/` como proyecto Flutter
  con objetivos Linux, Windows y macOS (primera entrega: **Linux**). Depende de `opentrpg_core` y
  `opentrpg_dnd5e` igual que `app/`.
- Comparte auth, almacén de confianza (CA propia y huella por host), caché drift, tiempo real
  SignalR, tema (los seis sets, tokens, AA verificado), tipografía, `StatValue` y textos. Ningún
  DTO ni regla duplicados.
- Sin `http://` implícito: la pantalla Servidor del núcleo ya valida y avisa. Las sesiones se
  guardan con `flutter_secure_storage` (Secret Service en Linux), como en Android.
- El estado de campaña (fichas en el mapa, combate en curso, jerarquía de mapas) va al servidor,
  en fases posteriores, con eventos. En local solo quedan las preferencias del puesto: atajos,
  pantalla del proyector y tamaño de ventana.

## Primera entrega (alcance de esta fase)

1. **Anfitrión `desktop/`:** `main.dart` como el de `app/` (mismos overrides) con
   `hostGameSystems = [Dnd5eUi()]`, ventana mínima de 1100×700 y título "OpenTRPG".
2. **Diseño adaptativo en el núcleo** (`core/ui/adaptive_scaffold.dart`):
   - con un ancho de 840 dp o más, `NavigationRail` (Material 3) en lugar de la barra inferior;
   - con 1200 dp o más, las vistas de campaña usan dos paneles (lista y detalle: personajes,
     lore, mapas);
   - la app Android también se beneficia en tablet. Probado a 400, 900 y 1400 dp.
3. **Mesa del DM de escritorio:** la misma pantalla de la fase 40, en dos columnas (Por aprobar y
   Grupo a la izquierda; acciones, botín y tiendas a la derecha).
4. **Mapa a pantalla completa con islas:**
   - el visor de mapas del núcleo (con la niebla de la fase 36) ocupa la ventana;
   - herramientas en una isla inferior: Mover, Nuevo punto, Revelar, Cubrir y Deshacer;
   - lista de mapas en una isla superior izquierda;
   - atajos de una letra que se anulan cuando hay un campo con foco, con una hoja de atajos
     (`?`) generada desde el mismo registro.
5. **Pincel de niebla:** pintar y cubrir con tamaño de pincel `[` `]`, deshacer (`Ctrl+Z`) y
   guardado con `PUT /maps/{id}/fog` y `If-Match` (412 → recarga y aviso).
6. **Proyector:** segunda ventana (`desktop_multi_window` o el mecanismo que permita el SDK
   estable, con justificación en el ADR) que muestra solo lo que el DM lleva con
   **"Llevar a la mesa"** (`L`). Incluye pausa (`B`) y el borde "En vivo en la mesa" en la ventana
   del DM cuando coinciden. Nada se ve en la TV sin esa acción.

Fuera de esta entrega: fichas de personajes sobre el mapa, iniciativa, imágenes para la mesa y la
distribución empaquetada (AppImage o Flatpak).

## Pruebas y CI

- Tests de widgets del anfitrión de escritorio con el `pumpRealApp` del núcleo: rail a ≥ 840 dp,
  dos paneles a ≥ 1200 dp, atajos anulados con foco en un campo, el pincel envía la máscara con
  `If-Match`, y "Llevar a la mesa" es lo único que cambia el estado del proyector.
- CI: un job `flutter build linux` y los tests de `desktop/`.
- `flutter analyze` del workspace sin avisos nuevos.
