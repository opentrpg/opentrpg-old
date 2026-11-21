# Product
<!-- impeccable:product-schema 1 -->

## Platform
android

## Users

- **Jugadores** en una partida **presencial** de rol de mesa: cada uno lleva su personaje en su
  teléfono, en la mano o apoyado en la mesa, entre dados, hojas y comida. Miran la app de reojo
  entre tiradas; el foco está en la mesa, no en la pantalla.
- **DM**: además del teléfono usa una laptop o tablet para dirigir (mesa del DM, mapas, aprobaciones)
  y a veces una TV o proyector a la vista de todos.
- La app está pensada **para cualquier grupo** que monte su instancia: el primer uso y los jugadores
  nuevos importan tanto como el DM veterano.

## Product Purpose

Companion app autohospedada para campañas de rol presenciales (hoy, D&D 5e SRD 5.1): la hoja
semiautomática del personaje, el combate, el inventario, el lore, los mapas, las sesiones y la
mesa del DM. Éxito: que durante la sesión nadie tenga que dejar de mirar a la mesa más de unos
segundos para saber o cambiar algo, y que el DM controle qué se revela y qué se aprueba.

## Positioning

No es un tablero virtual ni un juego en línea: acompaña una mesa física. El DM aprueba lo que no es
auto-seguimiento de combate, decide qué llega a la TV y qué ven los jugadores, y cada valor con
bonificación explica su origen. Autohospedada, de código abierto y multi-sistema (núcleo +
módulos).

## Operating Context

- Plataformas: Android (teléfono y tablet) y escritorio Flutter del DM en Linux (Windows y macOS
  más adelante, ADR 0014). Ambos con Material 3; el escritorio adapta la disposición (rail, dos
  paneles, atajos), no el lenguaje visual.
- Sesiones de varias horas, a menudo de noche y con **poca luz**: el modo oscuro es el principal.
- Teléfonos Android con APK directo; la URL del servidor la configura cada usuario. Sin red, solo
  lectura.
- Contenido real de las partidas: SRD más **paquetes de contenido** privados del administrador
  (suplementos de terceros con clases de 55–65 rasgos, listas de opciones de 16–18 elementos y
  cientos de hechizos y objetos, con textos largos en inglés). La interfaz tiene que escalar a esa
  densidad. Longitud medida de las descripciones: dotes con mediana de ~580 caracteres y hasta
  ~3.000; rasgos de clase con mediana de 365 y hasta más de 8.000; hechizos con mediana de ~500.
  Las tarjetas recortan y el texto completo se lee aparte.
- Condiciones: en un suplemento grande hay cientos de requisitos estructurados (nivel, opciones
  previas, subclase, raza, características, alternativas), 205 recursos con recarga, 50 fórmulas
  sobre características y niveles, y 94 modificadores de hoja de 18 tipos. Las condiciones de
  activación de los hechizos, en cambio, solo están en prosa: la app distingue lo que puede
  evaluar de lo que decide la mesa. Esto vale para cualquier sistema, no solo para 5e
  (`docs/specs/fase-38-condiciones-y-requisitos.md`).
- Eventos de campaña en tiempo real (SignalR) que solo notifican; el cliente vuelve a pedir por HTTP.

## Capabilities and Constraints

- Ver CLAUDE.md: permisos (Admin/User; Owner/DM/Player), `ChangeRequest`, auto-seguimiento de
  combate sin aprobación, descansos pedidos por el jugador y aprobados por el DM, nivel concedido
  por el DM.
- Contenido de reglas en inglés (SRD y paquetes); interfaz en **español con tuteo neutro**. Los
  términos del sistema que la UI muestra a menudo (clases, razas, tipos de daño, propiedades,
  armas y armaduras mundanas, condiciones) salen en español de un glosario, con el original
  atenuado en el detalle (ADR 0013).
- Nada con copyright de Wizards of the Coast en el repositorio; atribución CC-BY 4.0 del SRD
  obligatoria.
- Cliente de escritorio: Flutter desktop sobre los mismos paquetes (ADR 0014), Linux primero; la
  mesa (TV o proyector) es una segunda ventana que solo muestra lo que el DM lleva con "Llevar a
  la mesa".

## Brand Commitments

- Nombre: **OpenTRPG**. "TRPG" es el término de origen japonés para *tabletop RPG* (rol de mesa);
  la marca debe dejar clara esa relación.
- **Paleta mística y fantasiosa, que se note a gritos** (decisión del usuario): es una app para
  jugar rol de mesa con jugadores reales, no una app de banco ni de productividad. Nada de grises
  sobrios con un acento tímido.
- Iconos propios dibujados en el proyecto (`app/assets/icons/`); fuentes SIL OFL empaquetadas.
- No existe logo ni icono de lanzador propios (el actual es el de Flutter por defecto).

## Evidence on Hand

- Capturas de la app renderizada y crítica de diseño en `.impeccable/critique/`.
- No hay testimonios, usuarios ni métricas: no inventarlos.

## Product Principles

1. **La mesa primero**: la app se consulta de un vistazo y se cierra; nunca compite con la partida.
2. **Todo número se explica**: ningún `+X` sin su desglose a un toque.
3. **El DM decide lo que se revela**: nada llega a los jugadores ni a la TV sin su acción.
4. **Escalar a contenido real**: diseñar para el personaje de nivel 12 con un suplemento, no para el
   ejemplo de nivel 1.
5. **Claro para el que empieza, rápido para el veterano.**

## Accessibility & Inclusion

- WCAG AA en todas las combinaciones de color (ya verificado por test).
- Uso con poca luz: oscuro por defecto, sin superficies brillantes grandes.
- Objetivos táctiles de 48 dp; textos que respeten la escala de letra del sistema sin truncar
  etiquetas críticas.
