# ADR 0013 — Glosario en español para los términos del sistema

**Estado**: aceptado (2026-11-21). Fase 41 (`docs/specs/fase-41-glosario-espanol.md`). Refina la
decisión de idioma de [ADR 0003](0003-contenido-srd-5-1.md).

## Contexto

La decisión fijada era "contenido SRD en inglés, UI en español". En la práctica, la misma pantalla
mezclaba los dos idiomas y nombraba lo mismo de dos formas: "Human · Fighter 3" en la cabecera y
"Guerrero (nivel 3)" en el panel de clase; una tarjeta de ataque con "Longsword", "1d8+3 Slashing" y
"Versatile" junto a "Acción" y "Tirar daño". Para un jugador hispanohablante en la mesa son palabras
que se leen a cada momento, no textos de reglas que se consultan de vez en cuando.

Traducir todo el contenido no es viable: el SRD y los paquetes privados traen cientos de textos
largos de reglas, y los nombres propios (hechizos, rasgos, dotes, objetos mágicos) son los que los
jugadores buscan en sus libros. Y nada con copyright puede entrar en el repositorio.

## Decisión

- **Los términos del sistema que la interfaz muestra a menudo se muestran en español**, con un
  glosario cerrado indexado por el `index` del SRD
  (`app/packages/dnd5e/lib/i18n/glossary.dart`): las 12 clases y sus subclases, las razas y
  subrazas, los 13 tipos de daño, las propiedades y categorías de arma y armadura, las armas y
  armaduras **mundanas**, las 15 condiciones (y la concentración), las 8 escuelas de magia, los
  tamaños, los tipos de criatura, los idiomas y las monedas (pc, pp, pe, po y ppt: cobre,
  plata, electro, oro y platino; la API y los índices siguen con las abreviaturas del SRD y el
  formato sale de `formatCoins`).
- Son **términos sueltos de vocabulario** con la traducción de uso habitual en la comunidad
  hispanohablante; ninguno se copia de un texto con copyright. Se guardan en minúscula cuando siguen
  a otra palabra ("1d8 + 3 cortante") y la interfaz pone la mayúscula de etiqueta ("Envenenado",
  "Espada larga").
- **Los textos de reglas** (descripciones de hechizos, rasgos, dotes, objetos, criaturas) y **los
  nombres propios del contenido** (hechizos, rasgos, dotes, criaturas) siguen como vienen del SRD o
  del paquete. Los objetos mágicos fueron la excepción hasta la adenda de 2026-11-28: ahora también
  salen en español (ver abajo).
- **Objetos mágicos en español** (adenda, 2026-11-28, fase 47): a pedido de la usuaria, los 362
  objetos mágicos del SRD (incluidas sus variantes: "Arma +1", "Poción de curación mayor") se
  muestran en español desde `glossaryMagicItems` (`app/packages/dnd5e/lib/i18n/magic_items_glossary.dart`,
  grupo `GlossaryGroup.magicItems`), con el original atenuado en el detalle como el resto. Se
  reconocen por su `index` o su nombre, sea cual sea su categoría (las armas, armaduras y pociones
  mágicas del SRD tienen categoría `Weapon`, `Armor` o `Consumable`). La búsqueda los encuentra por
  los dos nombres ("Bag of Holding" y "Bolsa de contención"): `itemSearchIndexes` suma sus índices a
  `alsoIndexes` desde tres letras y como mucho 200. Un paquete sigue dando el suyo con
  `localizedNames`.
- **Rasgos de clase de los paneles** (adenda, 2026-11-21): los rasgos del SRD que los paneles de
  combate nombran en español ("Segundo aliento", "Oleada de acción") viven en el glosario
  (`glossaryFeatures`, por el índice del nombre base: "Action Surge (1 use)" → `action-surge`), no
  escritos a mano en cada panel. El panel y la pestaña Rasgos los muestran igual: el nombre en
  español y el original atenuado detrás ("Segundo aliento · *Second Wind*"); las variantes del SRD
  traducen su paréntesis ("(2 usos)", "(1/descanso)", "(nivel 7)"). Las opciones con dos puntos
  ("Channel Divinity: Turn Undead"), los rasgos sin entrada y los de los paquetes se quedan con su
  nombre.
- **El original nunca se pierde**: el detalle del compendio y del objeto lo muestran atenuado debajo
  del nombre en español ("Espada larga · *Longsword*"), y la búsqueda del compendio encuentra por los
  dos nombres ("espada larga" y "longsword").
- **Un índice sin traducción muestra el nombre original**, nunca un hueco ni la clave. Se busca por
  `index` y, cuando no lo hay (los ataques solo traen el nombre), por el nombre normalizado
  ("Crossbow, light" → `crossbow-light`); un objeto renombrado por el DM no coincide y se muestra con
  su nombre.
- **Paquetes de contenido**: campo opcional `localizedNames: { "es": "…" }` en clases, subclases,
  razas, subrazas, objetos y condiciones. El importador lo valida (códigos de idioma, una línea de
  ≤ 100 caracteres, no en un `extends`), lo guarda en `LocalizedNamesJson` (migración
  `AddCatalogLocalizedNames`) y el catálogo lo devuelve junto a `name`. La búsqueda de objetos lo
  consulta y admite `alsoIndexes`, los índices del glosario que la app añade a un término en español.
- El núcleo de la app no conoce el glosario: el contrato `GameSystemUi` gana `itemDisplayName`,
  `itemSubcategoryLabel` e `itemSearchIndexes`, que el módulo 5e implementa (inventario, tiendas,
  objetos de campaña).

## Consecuencias

- Las pantallas de combate, la cabecera, el roster del DM, el inventario, las tiendas, el compendio,
  el asistente y la subida de nivel ya no mezclan "Fighter", "Human", "Longsword", "Slashing" ni
  "Versatile" con el español.
- Un test lee los índices del seed del SRD del repositorio (`server/.../seed/srd`) y falla si un
  término de esos grupos queda sin traducción; otro garantiza que lo desconocido devuelve el original.
- Las traducciones que ya vivían repartidas (tipos de daño, condiciones, tamaños, tipos de criatura,
  idiomas, nombres de clase de `classThemes`) salen del glosario.
- Los paquetes que quieran nombres en español los declaran; sin ellos, el nombre del paquete se
  muestra tal cual.
- Si algún día la interfaz admite otro idioma, el glosario y `localizedNames` ya están indexados por
  código de idioma y por `index`.
