# ADR 0014 — Cliente de escritorio en Flutter

**Estado**: aceptado (2026-11-21). Fase 42 (`docs/specs/fase-42-escritorio-flutter.md`).

## Contexto

El DM dirige con una laptop y, a menudo, una TV o un proyector a la vista de todos. Una
contribución externa trajo un cliente de escritorio en Rust/egui que no se integró: era un tercer
lenguaje con DTOs y reglas 5e duplicados, un tema copiado a mano, polling en lugar de SignalR,
`http://` por defecto y el estado de campaña guardado solo en local. Sus ideas de UX sí valen:
islas flotantes sobre el mapa, el proyector con "Llevar a la mesa" y el pincel de niebla.

## Decisión

### Otro anfitrión del mismo código

- `desktop/` es un proyecto Flutter (paquete `opentrpg_desktop`) con objetivo **Linux** en esta
  entrega; Windows y macOS quedan para más adelante. Depende de `opentrpg_core` y
  `opentrpg_dnd5e` como `app/`: auth, almacén de confianza, caché drift, tiempo real, tema,
  tipografía, `StatValue`, textos y DTOs son los mismos. Ningún DTO ni regla duplicados.
- El arranque común vive en el núcleo: `hostOverrides` (`core/app/host_bootstrap.dart`) y
  `OpenTrpgApp` (`core/app/open_trpg_app.dart`). `app/lib/main.dart` y `desktop/lib/main.dart`
  solo eligen los sistemas (`[Dnd5eUi()]`) y lo propio del anfitrión (el número de compilación
  del APK en Android; la mesa en el escritorio).
- Assets y fuentes: `desktop/assets` es un **enlace simbólico** a `app/assets`, así las claves
  (`assets/icons/…`, `assets/brand/…`) son las mismas y no hay copias. Un test compara el bloque de
  assets y fuentes de los dos `pubspec.yaml`. En un checkout de Windows sin enlaces simbólicos hará
  falta otra solución (mover los assets al núcleo) cuando se añada ese objetivo.
- Ventana: título "OpenTRPG", 1400×900 al abrir y **1100×700 como mínimo**, fijados en el runner
  GTK (`linux/runner/my_application.cc`), sin dependencias.

### Un solo workspace de pub, con la raíz en el repositorio

pub exige que los miembros de un workspace estén **dentro** de su raíz (`"workspace" members must
be subdirectories`), así que `desktop/` no podía colgar de `app/`. La raíz del workspace pasa a la
raíz del repositorio (`pubspec.yaml` `opentrpg_workspace`, sin código) con cuatro miembros:
`app`, `app/packages/core`, `app/packages/dnd5e` y `desktop`. Hay **un solo `pubspec.lock`** (en la
raíz) para los dos anfitriones, así nunca resuelven versiones distintas del núcleo. `flutter pub
get` funciona desde la raíz o desde cualquier miembro; `flutter analyze` y `flutter test` se lanzan
en `app/` y en `desktop/`. La alternativa (un lock propio en `desktop/` con dependencias por ruta)
se descartó: dos resoluciones que pueden divergir.

Los tests de `desktop/` usan los fakes y el `pumpRealApp` de `app/test/helpers` con imports
relativos (`../../app/test/helpers/…`), sin copiarlos.

### Diseño adaptativo en el núcleo

`core/ui/adaptive_scaffold.dart`: con **840 dp** o más, `NavigationRail` (Material 3) en lugar de la
barra inferior, con las mismas claves de destino; con **1200 dp** o más, Personajes, Lore y Mapas
muestran lista y detalle a la vez (`ListDetailLayout`) y la Mesa del DM va en dos columnas. La app
Android se beneficia en tablet; el teléfono no cambia (probado a 400, 900 y 1400 dp).

### Mapa a pantalla completa, atajos y pincel

- Para el DM con 1200 dp o más, el visor de mapas del núcleo (`MapViewerPage`) se convierte en
  `MapWorkbench`: el mapa ocupa la ventana y las herramientas flotan en islas. El lienzo
  (`MapCanvas`) y las acciones de los puntos (`MapPinActions`) son los mismos que en el teléfono.
- Atajos de una letra desde un **registro** (`tableShortcuts`) que también genera la hoja de `?`;
  se anulan mientras un campo de texto tiene el foco.
- Pincel de niebla (`FogBrush`): la máscara del ADR 0011 se pinta en memoria, se deshace con
  `Ctrl+Z` y se guarda sola con `PUT /maps/{id}/fog` e `If-Match` de la revisión de partida; un 412
  recarga y avisa. El escritorio no añade estado de campaña local.

### La mesa (TV o proyector): segunda ventana con `desktop_multi_window`

- Las ventanas múltiples del SDK (`RegularWindow`) solo existen en el canal `main` tras una
  bandera experimental; el estable 3.50.1 no las ofrece. Se usa **`desktop_multi_window` 0.3.1**
  (Linux, Windows y macOS): cada ventana tiene su propio motor y se hablan por un canal entre
  ventanas (`opentrpg/table`).
- La ventana de la mesa **no tiene red ni sesión**: recibe una `TableScene` autocontenida (la
  imagen del mapa en bytes, la máscara opaca, solo los puntos que verían los jugadores y el
  encuadre del DM). No puede cargar nada por su cuenta.
- **Nada llega a la mesa sin "Llevar a la mesa" (`L`)**: el estado vive en el núcleo
  (`tableProjectorProvider`) y `bringToTable` es lo único que cambia la escena; encenderla muestra la
  pantalla de espera, `B` la pausa sin cambiar la escena. Cuando lo que ve el DM coincide con lo que
  muestra la mesa (misma firma de mapa, ediciones de niebla, puntos y encuadre), su ventana lleva el
  borde y el sello "En vivo en la mesa" en `moss`.
- Pantalla completa con F11 en la ventana de la mesa, por un canal propio del runner
  (`opentrpg/window`, `gtk_window_fullscreen`), registrado también en cada ventana nueva. El DM
  arrastra la ventana a la TV y pulsa F11: abrirla ya a pantalla completa taparía su propia pantalla
  cuando solo hay un monitor.
- En el teléfono y la tablet `projectorOutputProvider` es `null`: no hay mesa ni "Llevar a la mesa".

## Consecuencias

- La CI tiene un job de escritorio: `flutter test` y `flutter analyze` en `desktop/` y
  `flutter build linux` (el bundle queda como artefacto).
- El lock vive en la raíz; `app/pubspec.lock` deja de existir.
- La mesa usa la imagen completa del mapa como la app del jugador (ADR 0011); en una mesa presencial
  es aceptable.
- Quedan fuera: fichas sobre el mapa, iniciativa, imágenes para la mesa, recordar la pantalla del
  proyector y el tamaño de la ventana, y la distribución empaquetada (AppImage o Flatpak).

## Llavero del sistema en Linux

Las sesiones se guardan con `flutter_secure_storage` (Secret Service). Si no hay Secret Service,
o hay uno inutilizable (llavero bloqueado sin nadie que pida la contraseña), libsecret aborta el
proceso desde código nativo y Dart no puede capturarlo. Por eso el anfitrión de escritorio prueba
el llavero en un proceso hijo del mismo ejecutable (`--probe-keyring`, sin ventana) antes de
usarlo. Si el hijo falla, la sesión vive solo en memoria y hay que volver a entrar al abrir la
app. **Nunca se escriben tokens en un archivo de texto plano.** Verificado en este entorno:
- sin bus de sesión, arranca;
- con gnome-keyring bloqueado, arranca;
- antes del cambio, el segundo caso terminaba con `LibsecretError` y `Aborted`.
