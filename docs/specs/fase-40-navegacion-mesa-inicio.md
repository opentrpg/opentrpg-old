# Fase 40 — Navegación, Mesa del DM e Inicio en la identidad de resina

Contrato de la fase. Viene de la crítica de diseño (`.impeccable/critique/`, problema P2 de
navegación y observaciones de Inicio y Mesa del DM) y de las maquetas de referencia. Manda
`DESIGN.md`:
- un solo `FilledButton` por pantalla o grupo;
- tonales con `tonalButtonStyle`;
- **el dorado solo para "espera tu decisión" o "es tu turno"**;
- ningún color fijo.

Textos en español con tuteo neutro.

## 1. Navegación dentro de una campaña (`core/features/campaigns/ui/campaign_shell.dart`)

- La salida a la lista de campañas es una **flecha atrás estándar** con tooltip "Campañas". Hoy es
  un icono de castillo. El botón Atrás del sistema hace lo mismo.
- El título lleva el nombre de la campaña con su rol debajo ("Mesa del DM", "Jugador"). Si no
  cabe a 1.3×, el título baja a una segunda línea antes de recortarse.
- Acciones de la barra superior: como máximo **una** visible con icono, la más usada según el rol.
  - DM: "Por aprobar", con insignia de cantidad.
  - Jugador: "Mensajes", con insignia.
  - El resto va al menú de desbordamiento **con etiqueta de texto e icono**.
- La barra inferior de la campaña sigue con sus 3 destinos según el rol (ya es el patrón de
  Material para un contexto), sin cambios de estructura.

## 2. Mesa del DM (`core/features/session/ui/dm/…` y el módulo 5e del grupo)

Orden de arriba abajo:

1. **Por aprobar**: solo aparece si hay algo. Es la única superficie con borde y título en
   `oldGold`. Muestra las primeras 3 solicitudes (descansos y cambios de hoja), cada una con su
   resumen ("Fuerza 16 → 17"). Aprobar es el único botón relleno de la sección; "Revisar" es un
   botón de texto. "Ver todas (N)" lleva a la pantalla de solicitudes.
2. **Grupo**: un personaje por fila, con aro de resina pequeño, nombre, clase, una barra de PG fina
   (en `blood` cuando tiene un 25 % o menos) y los PG en cifras tabulares. Al tocar la fila se abre
   la hoja.
3. **Acciones de grupo**: los botones tonales actuales, en una cuadrícula de 2 columnas.
4. Botín, tiendas y lo demás, como hoy.

## 3. Inicio (`core/features/home/ui/home_page.dart` y la lista de campañas)

- Arriba, la tarjeta **Próxima sesión** si existe (ya hay `next_session_card.dart`): campaña,
  fecha y hora locales, confirmados, y la acción principal "Abrir a <personaje>" (jugador) o
  "Abrir la mesa" (DM).
- Lista **Tus campañas**: cada tarjeta muestra el nombre, tu personaje (o "Diriges · N jugadores")
  y una insignia de avisos (solicitudes por aprobar o mensajes sin leer) en `oldGold`.
- El pie técnico ("Servidor: http://…", "Conectado a opentrpg-api vX") sale de Inicio y queda
  solo en Perfil › Servidor.

## 4. Limpieza de la identidad (resto de la fase 37)

- **Regla del dorado reservado:** donde `oldGold` no marca decisión pendiente ni turno, pasa a otro
  rol:
  - el chip de tipo de acción "Acción adicional" pasa a `arcane` o a un tono propio de la
    familia `ActionKind` que no sea dorado, verificado por el test de contraste de tipos de
    acción;
  - el "quizás" de RSVP pasa a `boneMuted` o `arcane`;
  - el aviso de reconexión pasa a `arcane`;
  - la inspiración sí puede quedar en dorado (es "tu" recurso de turno), pero documéntalo.
- Borra lo que ya no se use de la identidad anterior: `flames.dart`, `wax_seal.dart`,
  `RuneBorderPainter`, y los comentarios de "old-gold brush border" en `ParchmentCard` y
  `StoneCard`. Antes de borrar, busca sus usos; lo que siga en uso se adapta.
- Corrige el comentario de `TitleFont.almendra` ("The default"): por defecto es Cinzel.
- Actualiza `DESIGN.md` donde cambie una regla.

## Pruebas

- La flecha atrás de la campaña lleva a Campañas y tiene tooltip.
- A 1.3× en 400 dp el título no se recorta en una línea sin antes bajar a dos.
- Por aprobar aparece solo con solicitudes, con un único botón relleno por fila, y "Ver todas"
  navega.
- La fila del grupo muestra PG y cambia a `blood` con un 25 % o menos.
- Inicio muestra la próxima sesión y las insignias, y ya no muestra el pie del servidor.
- Un test recorre el árbol de widgets de las pantallas principales y comprueba que `oldGold` solo
  aparece en los elementos marcados como "pendiente" o "turno" (por ejemplo con una `Key` o un
  widget marcador). Si eso es frágil, se cubre por pantalla.
- `flutter analyze` sin avisos nuevos y `flutter test` en verde, salvo el de sesiones que ya
  fallaba.
