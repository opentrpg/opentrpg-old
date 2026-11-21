# Fase 44 — Los tres P1 de la puntuación independiente

Contrato de la fase. Viene de la puntuación independiente de la app completa (25/40,
`.impeccable/critique/`), que señala tres problemas P1. Manda `DESIGN.md`, un mapa con el detalle
en `.impeccable/design-full.md`.

## 1. El botón de dados no tapa controles en reposo

- En la hoja (Combate y las pestañas de Detalle) y en el inventario, el contenido desplazable deja
  bajo su última fila el espacio del botón flotante (`fabClearance`, 96 dp).
- Además, en el primer viewport, **ningún control interactivo queda bajo el botón flotante**: si
  la última fila visible tiene una acción a la derecha (por ejemplo "Usar" de Oleada de acción),
  el botón no la tapa.
- Opción preferida: el botón se mueve o se encoge (Material: `FloatingActionButton` pequeño o
  extendido que se recoge al desplazar). Otra posibilidad válida es que las filas reserven el
  margen derecho bajo el botón.
- Test: a 400×860, a 1.0 y 1.3x, en Combate e Inventario, el rectángulo del botón flotante no se
  solapa con ningún `InkWell` o botón habilitado, en reposo y al final de la lista.

## 2. Deshacer en Daño, Curar y estados

- Al aplicar Daño o Curar (también temporales), un `SnackBar` de 5 s dice lo que pasó y ofrece
  deshacerlo: "−7 PG a Thorin · Deshacer", "+5 PG a Thorin · Deshacer". Deshacer restaura el
  estado anterior completo (PG, temporales y, si aplica, salvaciones de muerte o concentración
  afectadas), con una sola escritura al servidor (auto-seguimiento, sin `ChangeRequest`).
- Lo mismo al añadir o quitar un estado: "Envenenado añadido · Deshacer".
- Varios cambios seguidos: cada SnackBar deshace solo su cambio. Si el estado del servidor cambió
  entretanto (por un evento en tiempo real), Deshacer avisa en lugar de sobrescribir.
- Sin red, como el resto de escrituras.
- Test: aplicar y deshacer daño restaura los valores; el SnackBar dura 5 s; deshacer después de
  otro cambio no pisa el más reciente.

## 3. "Comprar" sin dinero suficiente

- Si el personaje que compra no puede pagar, "Comprar" está **deshabilitado** y la fila muestra
  "Te faltan N po" (ya existe), con un toque que lo explica.
- Si hay varios personajes del jugador, el selector de quién compra está en la cabecera ("Compras
  con …") y la habilitación se recalcula al cambiarlo.
- El DM (que aplica directo) puede seguir comprando para un personaje sin dinero solo si la
  operación del servidor lo permite; si no, igual que el jugador.
- Test: sin dinero, deshabilitado; al cambiar a un personaje con dinero, habilitado; con
  dinero, la compra funciona como antes.

## Pruebas generales

- `flutter analyze` sin avisos nuevos (los `deprecated_member_use` no cuentan) y las suites de
  app y escritorio completas en verde, sin excepciones.
