# Fase 43 — Las pantallas que el rediseño no había revisado

Contrato de la fase. Viene de la crítica de las 33 capturas de las pantallas que no habían pasado
por el ciclo de diseño (asistente, subida de nivel, compendio, tienda, inventario, biblioteca,
lore, sesiones, perfil, estados vacíos y diálogos). Manda `DESIGN.md`, que es un mapa; el detalle
está en `.impeccable/design-full.md`.

Reglas que se repiten:
- un solo `FilledButton` por grupo; los demás tonales (`tonalButtonStyle`) o con borde;
- Cinzel solo para nombres de personaje, títulos de pantalla y cabeceras de sección; los controles
  y las opciones elegibles van en Atkinson;
- el dorado solo para lo pendiente o el turno (`ReservedGold`);
- nada se recorta a 1.3x en 400 dp sin pasar antes a dos líneas;
- textos en español con tuteo neutro.

## P1

1. **Tienda** (`core/features/items/ui/shop_page.dart`):
   - "Comprar" deja de ser un botón relleno por fila: pasa a tonal o con borde, con el precio en
     cifras tabulares.
   - Una cabecera fija muestra el dinero del personaje que compra ("Tienes 8 ppt 7 po…", con
     `formatCoins`).
   - Un objeto que no puedes pagar se ve atenuado y con el motivo, sin esconderlo.
2. **Asistente de creación** (`dnd5e/lib/characters/ui/wizard/`):
   - El indicador de pasos lleva la etiqueta del paso actual y no repite iconos idénticos: un
     icono propio por paso, o una barra de progreso con "Paso N de M · Nombre".
   - El total de pasos no cambia al elegir clase: los pasos que no aplican se muestran como "no
     aplica", o el total se fija desde el principio.
   - Las tarjetas de opción (raza, clase, arquetipo) llevan el título en Atkinson 700, no en
     versalitas de Cinzel.
   - En el paso de equipo no se duplica título y subtítulo ("Chain Mail / Chain Mail"). Los
     encabezados de elección "(a) … o (b) …" van en Atkinson, con los nombres traducidos por el
     glosario cuando existan.
   - El segmentado de "Tirada (4d6, descarta el menor)" no puede ocupar cuatro líneas: usa
     etiquetas cortas ("Puntos", "Matriz", "Tirada", "Manual") con la explicación debajo.

## P2

3. **Detalle del compendio** (hechizo, clase, objeto):
   - La tabla de niveles de la clase se puede desplazar en horizontal y lo indica (sombra o
     degradado en el borde, o columnas fijas).
   - Las fichas usan el espacio: datos clave arriba en rejilla y la descripción con medida de
     lectura.
   - Las unidades frecuentes se traducen con el glosario: tiempo de lanzamiento ("1 action" → "1
     acción"), alcance ("150 feet" → "150 pies"), duraciones comunes y "Wondrous item" → "Objeto
     maravilloso". Sin traducción, se deja el original.
4. **Estados vacíos**: Inicio sin campañas explica qué hacer y ofrece las acciones reales: "Nueva
   campaña" (con permiso), "Importar campaña" y una línea "Si tu DM te invita, la verás aquí".
   Inventario vacío y otras listas vacías, con una línea útil y la acción principal.
5. **Títulos de barra a 1.3x**: "Subir de nivel · <nombre>" y el título de la tienda pasan a dos
   líneas antes de recortarse (como la barra de campaña).
6. **Insignia "Hecha"** de sesiones: si es dorada o marrón, pasa a un tono neutro (`bone-muted`
   o `moss`).
7. **Chip "Sintonizado"** a 1.3x: no baja de línea sola; la fila de chips se reorganiza.

## Pruebas

- Un test por punto, a 400 dp, a 1.0 y 1.3x donde aplique, con fuentes reales.
- La tienda tiene un solo `FilledButton` como mucho.
- El asistente mantiene el mismo total de pasos al cambiar de clase.
- La tabla de niveles se desplaza.
- El glosario cubre las unidades nuevas.
- `flutter analyze` sin avisos nuevos (los `deprecated_member_use` no cuentan) y la suite
  completa en verde, sin excepciones.
