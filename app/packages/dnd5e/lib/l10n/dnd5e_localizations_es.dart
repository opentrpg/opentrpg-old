// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'dnd5e_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class Dnd5eLocalizationsEs extends Dnd5eLocalizations {
  Dnd5eLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get combatItemsTitle => 'Objetos de combate';

  @override
  String get combatItemsLoadError =>
      'No se pudo cargar el inventario. Reintentar';

  @override
  String get combatItemsEmpty => 'Sin objetos de combate.';

  @override
  String combatItemsUsed(String name) {
    return 'Usado: $name.';
  }

  @override
  String get combatItemsEquipped => 'Equipado';

  @override
  String combatItemsCharges(int charges, int max) {
    return 'Cargas $charges/$max';
  }

  @override
  String combatItemsQuantity(int quantity) {
    return 'Cantidad $quantity';
  }

  @override
  String get combatItemsUse => 'Usar';

  @override
  String get partyRosterEmpty =>
      'No hay personajes jugadores activos en la campaña.';

  @override
  String get partyMemberNoClass => 'Sin clase';

  @override
  String partyMemberHp(int current, int max) {
    return 'PG $current / $max';
  }

  @override
  String partyMemberHpWithTemp(int current, int max, int temp) {
    return 'PG $current / $max (+$temp temp.)';
  }

  @override
  String partyMemberConcentration(String spell) {
    return 'Concentración: $spell';
  }

  @override
  String get partyMemberInspiration => 'Inspiración';

  @override
  String partyMemberClassLevel(String classes, int level) {
    return '$classes · Nivel $level';
  }

  @override
  String partyMemberStats(int armorClass, String initiative, int perception) {
    return 'CA $armorClass · Inic. $initiative · Perc. $perception';
  }

  @override
  String partyMemberDeathSaves(int successes, int failures) {
    return 'Salvaciones de muerte: $successes éxitos · $failures fallos';
  }

  @override
  String get partyMemberDead => 'Ha muerto';

  @override
  String partyMemberLevelUpTooltip(int level) {
    return 'Nivel concedido: sube a nivel $level';
  }

  @override
  String partyMemberLevelUp(int level) {
    return 'Nivel $level';
  }

  @override
  String get partyMemberPreparingTooltip => 'Preparando conjuros';

  @override
  String get partyMemberPreparing => 'Prepara';

  @override
  String partyMemberRestTooltip(String rest) {
    return 'Pide un $rest';
  }

  @override
  String get partyMemberShortRest => 'Descanso corto';

  @override
  String get partyMemberLongRest => 'Descanso largo';

  @override
  String partyMemberExhaustion(int level) {
    return 'Agotamiento $level';
  }

  @override
  String get hpBarLabel => 'Barra de PG';

  @override
  String hpBarValue(int current, int max) {
    return '$current de $max';
  }

  @override
  String dmSheetDamaged(String name, int amount) {
    return '$name recibe $amount de daño.';
  }

  @override
  String dmSheetHealed(String name, int amount) {
    return '$name recupera $amount PG.';
  }

  @override
  String dmSheetTemporarySet(String name, int amount) {
    return 'PG temporales de $name: $amount.';
  }

  @override
  String dmSheetMaxTitle(String name) {
    return 'PG máximos de $name';
  }

  @override
  String get dmSheetMaxLabel => 'PG máximos (0 = volver al cálculo)';

  @override
  String get dmSheetSave => 'Guardar';

  @override
  String get dmSheetMaxReset => 'PG máximos calculados de nuevo.';

  @override
  String get dmSheetMaxUpdated => 'PG máximos actualizados.';

  @override
  String dmSheetConditionAdded(String name) {
    return 'Condición añadida: $name.';
  }

  @override
  String dmSheetConditionRemoved(String name) {
    return 'Condición quitada: $name.';
  }

  @override
  String dmSheetNowNpc(String name) {
    return '$name es ahora un PNJ.';
  }

  @override
  String dmSheetNowOwnedBy(String name, String player) {
    return '$name es ahora de $player.';
  }

  @override
  String get dmSheetGone => 'Este personaje ya no está en el grupo.';

  @override
  String get dmSheetNpc => 'PNJ';

  @override
  String dmSheetPlayer(String name) {
    return 'Jugador: $name';
  }

  @override
  String get dmSheetUnknownPlayer => 'Desconocido';

  @override
  String get dmSheetChangePlayer => 'Cambiar jugador';

  @override
  String dmSheetTemporarySuffix(int temp) {
    return ' · $temp temporales';
  }

  @override
  String get dmSheetMaxButton => 'PG máx.';

  @override
  String get dmSheetAmount => 'Cantidad';

  @override
  String get dmSheetDamage => 'Daño';

  @override
  String get dmSheetHeal => 'Curar';

  @override
  String get dmSheetSetTemporary => 'Fijar temporales';

  @override
  String get dmSheetConditions => 'Condiciones';

  @override
  String get dmSheetRemove => 'Quitar';

  @override
  String get dmSheetNoConditions => 'Sin condiciones.';

  @override
  String get dmSheetAdd => 'Añadir';

  @override
  String get dmSheetOpenFull => 'Ver hoja completa';

  @override
  String get campaignRulesForbidden =>
      'Solo el dueño o un DM pueden cambiar las reglas de la campaña.';

  @override
  String get campaignRulesHpModesTitle => 'Puntos de golpe al subir de nivel';

  @override
  String get campaignRulesHpModesHint =>
      'Las formas de ganar puntos de golpe que pueden usar los jugadores. Al menos una sigue activa.';

  @override
  String todoLevelUp(int level) {
    return 'Subir a nivel $level';
  }

  @override
  String levelUpStepFraction(int step, int total) {
    return '$step / $total';
  }

  @override
  String levelUpCardTitle(String level) {
    return '¡Puedes subir a nivel $level!';
  }

  @override
  String partyWhoAll(int count) {
    return 'todos los personajes jugadores ($count)';
  }

  @override
  String partyWhoCount(int count) {
    return '$count personajes';
  }

  @override
  String partyRestTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'short': 'Descanso corto',
      'other': 'Descanso largo',
    });
    return '$_temp0';
  }

  @override
  String partyRestConfirm(String kind, String who) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'short': 'descanso corto',
      'other': 'descanso largo',
    });
    return '¿Declarar un $_temp0 para $who?';
  }

  @override
  String get partyRestConfirmButton => 'Descansar';

  @override
  String partyRestApplied(String kind, String who) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'short': 'Descanso corto',
      'other': 'Descanso largo',
    });
    return '$_temp0 aplicado a $who.';
  }

  @override
  String get partyGrantLevelTitle => 'Conceder nivel';

  @override
  String partyGrantLevelConfirm(String who) {
    return '¿Conceder el siguiente nivel a $who? Cada jugador lo elegirá desde su sesión; quien ya tenga un nivel pendiente no acumula otro.';
  }

  @override
  String get partyGrantLevelConfirmButton => 'Conceder';

  @override
  String partyGrantLevelDone(String who) {
    return 'Nivel concedido a $who.';
  }

  @override
  String get partyNewDayTitle => 'Nuevo día';

  @override
  String partyNewDayConfirm(String who) {
    return '¿Empezar un nuevo día para $who? Vuelven los recursos que se recuperan al amanecer o cada día.';
  }

  @override
  String get partyNewDayConfirmButton => 'Empezar día';

  @override
  String partyNewDayDone(String who) {
    return 'Nuevo día para $who.';
  }

  @override
  String get partyMessageSent => 'Mensaje enviado.';

  @override
  String get partyMessagesSent => 'Mensajes enviados.';

  @override
  String get partyTitle => 'Grupo';

  @override
  String partyNpcsLink(int count) {
    return 'PNJ ($count)';
  }

  @override
  String get partyRetry => 'Reintentar';

  @override
  String get partyActionsTitle => 'Acciones de grupo';

  @override
  String get partyActionShortRest => 'Descanso corto';

  @override
  String get partyActionLongRest => 'Descanso largo';

  @override
  String get partyActionGrantLevel => 'Conceder nivel';

  @override
  String get partyActionNewDay => 'Nuevo día';

  @override
  String get partyActionMessage => 'Mensaje secreto';

  @override
  String get partyActionCombat => 'Combate';

  @override
  String get partyActionDice => 'Dados';

  @override
  String partyClearSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seleccionados · Quitar selección',
      one: '1 seleccionado · Quitar selección',
    );
    return '$_temp0';
  }

  @override
  String get encounterNoMapsTitle => 'Esta campaña no tiene mapas';

  @override
  String get encounterNoMapsMessage =>
      'El combate se dirige sobre la mesa de mapas, con el mapa en el medio y la iniciativa al lado. Sube un mapa en Mapas para llevarlo a la mesa.';

  @override
  String get encounterTitle => 'Combate';

  @override
  String encounterRollMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Faltan las iniciativas de $count jugadores: pueden escribirlas en sus móviles, o tú en sus filas.',
      one: 'Falta la iniciativa de un jugador: puede escribirla en su móvil, o tú en su fila.',
      zero: 'Todos tienen iniciativa.',
    );
    return '$_temp0';
  }

  @override
  String encounterRolled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Iniciativa tirada para $count.',
      one: 'Iniciativa tirada.',
    );
    return '$_temp0';
  }

  @override
  String get encounterRemoveTitle => 'Sacar del combate';

  @override
  String encounterRemoveCreature(String name) {
    return '$name sale del combate con su vida y su iniciativa. Para volver hay que sumarlo de nuevo.';
  }

  @override
  String encounterRemoveCharacter(String name) {
    return '$name sale del combate; su vida queda en su hoja.';
  }

  @override
  String get encounterRemoveConfirm => 'Sacar';

  @override
  String encounterRemoved(String name) {
    return '$name salió del combate.';
  }

  @override
  String get encounterEnd => 'Terminar combate';

  @override
  String get encounterEndMessage =>
      'Salen los monstruos y los PNJ que no son aliados. El grupo se queda, sin iniciativa, listo para el próximo combate. Nadie pierde sus puntos de golpe.';

  @override
  String get encounterEndConfirm => 'Terminar';

  @override
  String get encounterEnded => 'Combate terminado.';

  @override
  String get encounterCloseSheet => 'Cerrar la hoja';

  @override
  String encounterCombatantsCount(int count) {
    return '$count combatientes';
  }

  @override
  String get encounterHideInitiative => 'Ocultar la iniciativa';

  @override
  String get encounterShowInitiative => 'Mostrar la iniciativa';

  @override
  String get encounterPreviousTurn => 'Turno anterior (Mayús+T)';

  @override
  String get encounterFirstTurn => 'Primer turno';

  @override
  String get encounterFirstTurnTooltip => 'Primer turno (T)';

  @override
  String get encounterNextTurn => 'Siguiente turno';

  @override
  String get encounterNextTurnTooltip => 'Siguiente turno (T)';

  @override
  String get encounterStart => 'Empezar combate';

  @override
  String encounterRound(int round) {
    return 'Ronda $round';
  }

  @override
  String get encounterTurnOf => 'Turno de';

  @override
  String encounterTurnPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Faltan $count iniciativas',
      one: 'Falta 1 iniciativa',
      zero: 'Listos para el primer turno',
    );
    return '$_temp0';
  }

  @override
  String get encounterInitiativeTitle => 'Iniciativa';

  @override
  String encounterRollTooltip(String shortcut) {
    return 'Tira la de los monstruos y los PNJ ($shortcut); los jugadores escriben la suya en su móvil o tú en su fila';
  }

  @override
  String get encounterRollButton => 'Tirar iniciativa';

  @override
  String get encounterNobodyTitle => 'Nadie en combate';

  @override
  String get encounterNobodyMessage =>
      'Empieza con el grupo y después suma los monstruos.';

  @override
  String get encounterAddParty => 'Sumar al grupo';

  @override
  String get encounterAddCreature => '+ Monstruo';

  @override
  String get encounterAddGroup => '+ Todo el grupo';

  @override
  String get encounterAddMenu => 'Añadir al combate';

  @override
  String get encounterShortcutShiftT => 'Mayús+T';

  @override
  String get encounterShortcutShiftI => 'Mayús+I';

  @override
  String get encounterHintGroupFight => 'Combate';

  @override
  String get encounterHintGroupWindows => 'Ventanas de la mesa';

  @override
  String get encounterHintNext =>
      'Siguiente turno (el primero, si aún no empezó)';

  @override
  String get encounterHintPrevious => 'Turno anterior';

  @override
  String get encounterHintRoll =>
      'Tirar la iniciativa de los monstruos y los PNJ';

  @override
  String get encounterHintEscWide =>
      'Cerrar la hoja abierta o la ventana en primer plano';

  @override
  String get encounterHintEscNarrow => 'Cerrar la hoja abierta';

  @override
  String encounterHintToggleWindow(String tool) {
    return 'Abrir o cerrar $tool';
  }

  @override
  String get encounterHintPinKey => 'Chinche';

  @override
  String get encounterHintPin =>
      'Fijar la ventana en el panel al costado del mapa, debajo de las otras; otra vez, soltarla';

  @override
  String get encounterHintDividersKey => 'Divisores';

  @override
  String get encounterHintDividers =>
      'Cambiar el ancho del panel y el alto de cada ventana fijada';

  @override
  String get encounterHintMemoryKey => 'Memoria';

  @override
  String get encounterHintMemory =>
      'Cada ventana recuerda dónde quedó, su tamaño y si estaba abierta';

  @override
  String get toolRailInitiative => 'Iniciativa';

  @override
  String get toolRailCharacters => 'Personajes';

  @override
  String get toolRailDocuments => 'Documentos';

  @override
  String get toolRailNpc => 'PNJ rápido';

  @override
  String get toolRailImages => 'Imágenes';

  @override
  String get toolRailRolls => 'Tiradas';

  @override
  String toolRailButton(String tool, String shortcut) {
    return '$tool · $shortcut';
  }

  @override
  String get toolRailShow => 'Mostrar las herramientas';

  @override
  String get toolRailFold => 'Plegar las herramientas';

  @override
  String get toolRailHelpTooltip => 'Herramientas de la mesa · ?';

  @override
  String get toolRailHelpShortcuts => 'Atajos';

  @override
  String get toolRailHelpClose => 'Cerrar';

  @override
  String get toolRailHelpToggleKey => 'abrir o cerrar esta ventana';

  @override
  String get toolRailHelpPin => 'Chinche';

  @override
  String get toolRailHelpPinDoes =>
      'la fija en el panel al costado del mapa, debajo de las que ya están ahí (sin panel, se abre del lado más cercano); el mapa se achica una sola vez para dejarle lugar. Otra vez, la suelta y vuelve a flotar donde estaba.';

  @override
  String get toolRailHelpWindow => 'La ventana';

  @override
  String get toolRailHelpWindowDoes =>
      'se mueve por el título y cambia de tamaño por la esquina; fijada, por los divisores del panel. Siempre recuerda dónde quedó, su tamaño y si estaba abierta.';

  @override
  String get toolRailHelpInitiativePurpose =>
      'El orden del combate: quién juega y cuándo, con la vida de cada uno.';

  @override
  String get toolRailHelpInitiativeNextDoes =>
      'pasa al que sigue; el primero, si aún no empezó.';

  @override
  String get toolRailHelpInitiativeRollDoes =>
      'tira la de los monstruos y los PNJ; los jugadores escriben la suya en su móvil o tú en su fila.';

  @override
  String get toolRailHelpInitiativeEndDoes =>
      'saca a los monstruos y deja al grupo listo para el próximo.';

  @override
  String get toolRailHelpFilter => 'Filtro';

  @override
  String get toolRailHelpFilterDoes =>
      'muestra solo a los aliados, los neutrales o los enemigos.';

  @override
  String get toolRailHelpRow => 'Una fila';

  @override
  String get toolRailHelpRowDoes =>
      'abre su hoja a la derecha; Ctrl+clic suma otro y Mayús+clic, un tramo.';

  @override
  String get toolRailHelpAdd => '+ Monstruo, + Todo el grupo';

  @override
  String get toolRailHelpAddDoes => 'suman combatientes.';

  @override
  String get toolRailHelpTurnsKey => 'T / Mayús+T';

  @override
  String get toolRailHelpTurnsKeyDoes => 'siguiente turno / turno anterior';

  @override
  String get toolRailHelpRollKeyDoes => 'tirar la iniciativa';

  @override
  String get toolRailHelpEscKeyDoes => 'cerrar la hoja abierta';

  @override
  String get toolRailHelpCharactersPurpose =>
      'Los personajes de la campaña: primero los jugadores, después los PNJ.';

  @override
  String get toolRailHelpCharactersAddDoes => 'suma al personaje al combate.';

  @override
  String get toolRailHelpInCombat => 'En combate';

  @override
  String get toolRailHelpInCombatDoes =>
      'ya está peleando: no se suma dos veces.';

  @override
  String get toolRailHelpDocumentsPurpose =>
      'Los PDF de la biblioteca, con los recomendados para la campaña primero.';

  @override
  String get toolRailHelpSearch => 'Buscar documento';

  @override
  String get toolRailHelpSearchDoes => 'filtra la lista por título.';

  @override
  String get toolRailHelpDocument => 'Un documento';

  @override
  String get toolRailHelpDocumentDoes =>
      'lo abre aquí, con sus páginas, el zoom y \"Ir a la página\".';

  @override
  String get toolRailHelpMagnifier => 'Lupa';

  @override
  String get toolRailHelpMagnifierDoes => 'busca palabras dentro del PDF.';

  @override
  String get toolRailHelpBack => 'Volver a la lista';

  @override
  String get toolRailHelpBackDoes =>
      'regresa a los documentos; al cerrar y abrir sigue en el mismo.';

  @override
  String get toolRailHelpFindKeyDoes => 'buscar en el PDF abierto';

  @override
  String get toolRailHelpNpcPurpose =>
      'Un PNJ inventado en un momento: nombre y raza, para cuando los jugadores preguntan.';

  @override
  String get toolRailHelpAnother => 'Otro';

  @override
  String get toolRailHelpAnotherDoes =>
      'inventa otro nombre (y otra raza, si no está fija).';

  @override
  String get toolRailHelpPadlock => 'Candado';

  @override
  String get toolRailHelpPadlockDoes =>
      'fija la raza: \"Otro\" solo cambia el nombre.';

  @override
  String get toolRailHelpSave => 'Guardar';

  @override
  String get toolRailHelpSaveDoes =>
      'crea el PNJ en la campaña; la clase y el resto se completan en su hoja.';

  @override
  String get toolRailHelpImagesPurpose =>
      'Imágenes de esta compu (retratos, objetos, edificios) para mostrar en el proyector. La lista se guarda en esta compu para la campaña; no se sube al servidor.';

  @override
  String get toolRailHelpImagesAdd => 'Agregar imagen de la compu';

  @override
  String get toolRailHelpImagesAddDoes =>
      'elige un archivo y lo suma a la lista.';

  @override
  String get toolRailHelpImage => 'Una imagen';

  @override
  String get toolRailHelpImageDoes =>
      'la muestra entera en el proyector, que tiene que estar prendido (se prende con \"Llevar a la mesa\" en el mapa). La que está en la mesa tiene el borde violeta.';

  @override
  String get toolRailHelpImageOnTable => 'La imagen en la mesa';

  @override
  String get toolRailHelpImageOnTableDoes =>
      'otro toque la quita: vuelve el mapa que había, o la pantalla de espera.';

  @override
  String get toolRailHelpImageRemoveDoes =>
      'la quita de la lista (el archivo no se toca).';

  @override
  String get toolRailHelpBring => 'Llevar a la mesa';

  @override
  String get toolRailHelpBringDoes =>
      'en el mapa, vuelve a poner el mapa en el proyector.';

  @override
  String get toolRailHelpRollsPurpose =>
      'El historial de las tiradas de los jugadores, en vivo: quién tiró, para qué y cuánto sacó, con la hora. El servidor recuerda las últimas de la campaña hasta que se reinicia.';

  @override
  String get toolRailHelpRollsTotal => 'Número a la derecha';

  @override
  String get toolRailHelpRollsTotalDoes =>
      'el total; dorado si fue crítico, rojo si fue pifia.';

  @override
  String get toolRailHelpRollsDetail => 'Debajo del nombre';

  @override
  String get toolRailHelpRollsDetailDoes =>
      'la hora, la expresión y los dados que salieron.';

  @override
  String get attitudeAlly => 'Aliado';

  @override
  String get attitudeNeutral => 'Neutral';

  @override
  String get attitudeEnemy => 'Enemigo';

  @override
  String get attitudeAllies => 'Aliados';

  @override
  String get attitudeNeutrals => 'Neutrales';

  @override
  String get attitudeEnemies => 'Enemigos';

  @override
  String get attitudeAll => 'Todos';

  @override
  String get attitudeLocked =>
      'Los personajes de los jugadores siempre son aliados';

  @override
  String attitudeFilterCount(String label, int count) {
    return '$label: $count';
  }

  @override
  String get combatantKindCreature => 'Monstruo';

  @override
  String get combatantKindNpc => 'PNJ';

  @override
  String get combatantKindCharacter => 'Personaje';

  @override
  String get combatantDownCreature => 'Muerto';

  @override
  String get combatantDownCharacter => 'Inconsciente';

  @override
  String get combatantInitiativeChange => 'Cambiar iniciativa';

  @override
  String combatantInitiativeLabel(String value) {
    return 'Iniciativa $value';
  }

  @override
  String get combatantInitiativeUnrolled => 'sin tirar';

  @override
  String combatantHpLabel(int current, int max) {
    return 'PG $current de $max';
  }

  @override
  String get combatantActive => 'Es su turno';

  @override
  String combatantTemporary(int amount) {
    return '+$amount temp';
  }

  @override
  String get combatantHpBarLabel => 'Barra de PG';

  @override
  String combatantHpBarValue(int current, int max, int temp) {
    String _temp0 = intl.Intl.pluralLogic(
      temp,
      locale: localeName,
      other: '$current de $max, $temp temporales',
      zero: '$current de $max',
    );
    return '$_temp0';
  }

  @override
  String combatantHpOutOf(int max) {
    return '/ $max PG';
  }

  @override
  String combatantTemporaryFigure(int amount) {
    return 'Temporal: $amount';
  }

  @override
  String get combatantSheetNoClass => 'Sin clase';

  @override
  String combatantSheetSubtitle(String kind, String classes, int level) {
    return '$kind · $classes · Nivel $level';
  }

  @override
  String get combatantSheetAc => 'CA';

  @override
  String get combatantSheetSpeed => 'Velocidad';

  @override
  String get combatantSheetInitiative => 'Iniciativa';

  @override
  String get combatantSheetLoadError =>
      'No se pudo cargar la ficha de la criatura.';

  @override
  String get combatantSheetOpenFull => 'Ver hoja completa';

  @override
  String hpBlockTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cambio de vida para $count combatientes',
      one: 'Cambio de vida',
    );
    return '$_temp0';
  }

  @override
  String get hpBlockHint => '-7, +5 o t8 y Enter';

  @override
  String get hpBlockDamage => 'Daño';

  @override
  String get hpBlockHeal => 'Curar';

  @override
  String get hpBlockTemporary => 'Temporal';

  @override
  String get hpBlockRules =>
      'El daño consume primero la vida temporal. La temporal no se suma: queda la mayor.';

  @override
  String get hpBlockUndo => 'Deshacer último cambio';

  @override
  String hpBlockUndone(String description) {
    return 'Deshecho: $description';
  }

  @override
  String get hpBlockErrorEmpty => 'Escribe una cantidad.';

  @override
  String hpBlockErrorFormat(int max) {
    return 'Escribe -7 para daño, +5 para curar o t8 para temporales (hasta $max).';
  }

  @override
  String hpBlockDescribeDamage(int amount, String who) {
    return '−$amount daño a $who';
  }

  @override
  String hpBlockDescribeHeal(int amount, String who) {
    return '+$amount curación a $who';
  }

  @override
  String hpBlockDescribeTemporary(int amount, String who) {
    return '$amount temporales a $who';
  }

  @override
  String get addCombatantCancel => 'Cancelar';

  @override
  String get addCreatureTitle => 'Añadir monstruo';

  @override
  String get addCreatureSearch =>
      'Busca por nombre (en cualquier idioma) o tipo';

  @override
  String get addCreatureLoadError =>
      'No se pudo cargar el compendio. Reintentar';

  @override
  String get addCreatureNone => 'Ninguna criatura coincide.';

  @override
  String addCreatureSubtitle(
    String source,
    String type,
    String rating,
    int armorClass,
    int hitPoints,
  ) {
    return '$source · $type · VD $rating · CA $armorClass · $hitPoints PG';
  }

  @override
  String get addCreatureCount => 'Cantidad';

  @override
  String get addCreatureLess => 'Uno menos';

  @override
  String get addCreatureMore => 'Uno más';

  @override
  String get addCreatureAdd => 'Añadir';

  @override
  String addCreatureAddCount(int count) {
    return 'Añadir $count';
  }

  @override
  String get addCharacterLoadError => 'No se pudo cargar el grupo.';

  @override
  String get addGroupTitle => 'Añadir al combate';

  @override
  String get addGroupEmpty =>
      'Todos los personajes activos ya están en el combate.';

  @override
  String addGroupConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Añadir $count',
      zero: 'Añadir',
    );
    return '$_temp0';
  }

  @override
  String addCharacterNpcClasses(String classes) {
    return 'PNJ · $classes';
  }

  @override
  String addCharacterPlayerClasses(String player, String classes) {
    return '$player · $classes';
  }

  @override
  String get addCharacterPlayer => 'Jugador';

  @override
  String initiativeTitle(String name) {
    return 'Iniciativa de $name';
  }

  @override
  String initiativeBonus(String bonus) {
    return 'Bonificador $bonus';
  }

  @override
  String get initiativeClear => 'Borrar';

  @override
  String get initiativeCancel => 'Cancelar';

  @override
  String get initiativeSave => 'Guardar';

  @override
  String get ownInitiativeTitle => 'Tira iniciativa';

  @override
  String ownInitiativeHint(String name, String bonus) {
    return '$name: escribe tu total (d20 $bonus).';
  }

  @override
  String get ownInitiativeSend => 'Enviar';

  @override
  String get ownInitiativeSent => 'Iniciativa enviada.';

  @override
  String get combatantWaitingRoll => 'Espera su tirada';

  @override
  String get charactersWindowLoadError => 'No se pudo cargar. Reintentar';

  @override
  String get charactersWindowEmptyTitle => 'Sin personajes';

  @override
  String get charactersWindowEmptyMessage =>
      'La campaña no tiene personajes activos.';

  @override
  String get charactersWindowPlayers => 'Jugadores';

  @override
  String get charactersWindowNpc => 'PNJ';

  @override
  String charactersWindowHeading(String title, int count) {
    return '$title · $count';
  }

  @override
  String get charactersWindowNoClass => 'Sin clase';

  @override
  String get charactersWindowPlayer => 'Jugador';

  @override
  String charactersWindowSubtitle(String who, String classes, int level) {
    return '$who · $classes · Nivel $level';
  }

  @override
  String get charactersWindowFighting => 'Ya está en el combate';

  @override
  String get charactersWindowAdd => 'Sumar al combate';

  @override
  String npcGeneratorSavedJoined(String name) {
    return 'Guardado y sumado al combate: $name';
  }

  @override
  String npcGeneratorSaved(String name) {
    return 'Guardado: $name';
  }

  @override
  String get npcGeneratorOpenSheet => 'Abrir hoja';

  @override
  String get npcGeneratorRacesError =>
      'No se pudieron cargar las razas. Reintentar';

  @override
  String get npcGeneratorNoRaces => 'La campaña no tiene razas disponibles.';

  @override
  String get npcGeneratorName => 'Nombre';

  @override
  String get npcGeneratorAgainLocked => 'Otro nombre';

  @override
  String get npcGeneratorAgain => 'Otro nombre y otra raza';

  @override
  String get npcGeneratorRace => 'Raza';

  @override
  String get npcGeneratorUnlock => 'Raza fija: \"Otro\" solo cambia el nombre';

  @override
  String get npcGeneratorLock => 'Fijar la raza';

  @override
  String get npcGeneratorLater =>
      'La clase, el lugar y el resto se completan después, en su hoja.';

  @override
  String get npcGeneratorSave => 'Guardar';

  @override
  String get npcGeneratorSaveJoin => 'Guardar y sumar al combate';

  @override
  String get projectorImagesDesktopOnly =>
      'El proyector solo está en la app de escritorio.';

  @override
  String get projectorImagesOff =>
      'El proyector está apagado. Prendelo con \"Llevar a la mesa\" en el mapa y después elegí la imagen.';

  @override
  String projectorImagesShown(String name) {
    return 'En la mesa: $name';
  }

  @override
  String projectorImagesOpenError(String name) {
    return 'No se pudo abrir $name. ¿Se movió o se borró el archivo?';
  }

  @override
  String projectorImagesRemoved(String name) {
    return 'Quitaste $name de la mesa.';
  }

  @override
  String projectorImagesBack(String name) {
    return 'En la mesa otra vez: $name';
  }

  @override
  String projectorImagesRemoveError(String name) {
    return 'No se pudo quitar $name de la mesa.';
  }

  @override
  String get projectorImagesAdd => 'Agregar imagen de la compu';

  @override
  String get projectorImagesEmpty =>
      'Sumá retratos, objetos o lugares para mostrarlos en el proyector con un clic.';

  @override
  String projectorImagesTileHide(String name) {
    return 'Quitar $name de la mesa';
  }

  @override
  String projectorImagesTileShow(String name) {
    return 'Mostrar $name en el proyector';
  }

  @override
  String get projectorImagesHide => 'Quitar';

  @override
  String get projectorImagesShow => 'Mostrar';

  @override
  String get projectorImagesRemoveFromList => 'Quitar de la lista';

  @override
  String get encounterRetry => 'Reintentar';

  @override
  String get catalogAllMasculine => 'Todos';

  @override
  String get catalogAllFeminine => 'Todas';

  @override
  String get catalogYes => 'Sí';

  @override
  String get catalogNo => 'No';

  @override
  String get catalogRetry => 'Reintentar';

  @override
  String get catalogNotFound => 'No se encontró este elemento del compendio.';

  @override
  String get catalogDetailTooltip => 'Ver detalle';

  @override
  String get catalogNoDescription => 'Sin descripción.';

  @override
  String get catalogDescription => 'Descripción';

  @override
  String get catalogReferenceEmpty => 'Sin descripción en el catálogo.';

  @override
  String get catalogAbilityBonuses => 'Bonos de característica';

  @override
  String get catalogSkills => 'Habilidades';

  @override
  String get catalogLanguages => 'Idiomas';

  @override
  String get catalogTraits => 'Rasgos';

  @override
  String get catalogLevel => 'Nivel';

  @override
  String catalogLevelNumber(int level) {
    return 'Nivel $level';
  }

  @override
  String get catalogClass => 'Clase';

  @override
  String get catalogSubclass => 'Subclase';

  @override
  String get catalogType => 'Tipo';

  @override
  String get catalogSpeed => 'Velocidad';

  @override
  String get catalogRange => 'Alcance';

  @override
  String get catalogDamage => 'Daño';

  @override
  String get catalogArmorClass => 'Clase de armadura';

  @override
  String get catalogSavingThrows => 'Salvaciones';

  @override
  String get catalogSpells => 'Conjuros';

  @override
  String catalogBackgroundLanguagesChoose(int count) {
    return 'Idiomas ($count)';
  }

  @override
  String get catalogBackgroundChoiceTools => 'Herramientas';

  @override
  String get catalogBackgroundChoiceCantrip => 'Truco';

  @override
  String get catalogBackgroundChoiceFeats => 'Dote';

  @override
  String get catalogBackgroundChoiceTraitOptions => 'Rasgos a elegir';

  @override
  String get catalogBackgroundEquipment => 'Equipo';

  @override
  String get catalogBackgroundChoices => 'Elecciones';

  @override
  String get catalogBackgroundFeature => 'Rasgo';

  @override
  String get catalogBackgroundFeatureFallback => 'Rasgo del trasfondo';

  @override
  String get catalogBackgroundPersonalityTraits => 'Rasgos de personalidad';

  @override
  String get catalogBackgroundIdeals => 'Ideales';

  @override
  String get catalogBackgroundBonds => 'Vínculos';

  @override
  String get catalogBackgroundFlaws => 'Defectos';

  @override
  String get catalogBeastAbilityStr => 'FUE';

  @override
  String get catalogBeastAbilityDex => 'DES';

  @override
  String get catalogBeastAbilityCon => 'CON';

  @override
  String get catalogBeastAbilityInt => 'INT';

  @override
  String get catalogBeastAbilityWis => 'SAB';

  @override
  String get catalogBeastAbilityCha => 'CAR';

  @override
  String get catalogBeastSenseDarkvision => 'Visión en la oscuridad';

  @override
  String get catalogBeastSenseBlindsight => 'Vista ciega';

  @override
  String get catalogBeastSenseTremorsense => 'Sentido sísmico';

  @override
  String get catalogBeastSenseTruesight => 'Visión verdadera';

  @override
  String get catalogBeastTitle => 'Criatura';

  @override
  String catalogBeastChallengeShort(String value) {
    return 'VD $value';
  }

  @override
  String catalogBeastArmorClassShort(int value) {
    return 'CA $value';
  }

  @override
  String catalogBeastHitPointsShort(int value) {
    return '$value PG';
  }

  @override
  String get catalogBeastChallenge => 'Desafío';

  @override
  String catalogBeastChallengeValue(String rating, int xp) {
    return 'VD $rating ($xp PX)';
  }

  @override
  String catalogBeastNaturalArmor(int ac) {
    return '$ac (armadura natural)';
  }

  @override
  String get catalogBeastHitPoints => 'Puntos de golpe';

  @override
  String get catalogBeastVulnerabilities => 'Vulnerabilidades';

  @override
  String get catalogBeastResistances => 'Resistencias';

  @override
  String get catalogBeastDamageImmunities => 'Inmunidades al daño';

  @override
  String get catalogBeastConditionImmunities => 'Inmunidades a condiciones';

  @override
  String get catalogBeastSenses => 'Sentidos';

  @override
  String catalogBeastPassivePerception(int value) {
    return 'Percepción pasiva $value';
  }

  @override
  String catalogBeastSaveDc(int dc, String ability) {
    return 'CD $dc de $ability';
  }

  @override
  String get catalogBeastActions => 'Acciones';

  @override
  String get catalogBeastReactions => 'Reacciones';

  @override
  String get catalogBeastLegendaryActions => 'Acciones legendarias';

  @override
  String get catalogBeastSrdNotice =>
      'Contenido del SRD 5.1 (CC-BY 4.0). Los textos de las bestias están en inglés.';

  @override
  String catalogBeastAttack(String bonus) {
    return 'Ataque $bonus';
  }

  @override
  String catalogBeastAttackRoll(String name) {
    return '$name: ataque';
  }

  @override
  String catalogBeastDamage(String dice) {
    return 'Daño $dice';
  }

  @override
  String catalogBeastDamageRoll(String name) {
    return '$name: daño';
  }

  @override
  String get catalogClassAuxiliaryLevel =>
      'Nivel auxiliar (se toma una sola vez, después del nivel 1)';

  @override
  String get catalogClassRequirements => 'Requisitos';

  @override
  String get catalogClassCasting => 'Lanzamiento';

  @override
  String get catalogClassCountsAsCaster =>
      'Cuenta como un nivel más de tu clase lanzadora';

  @override
  String get catalogClassHitDie => 'Dado de golpe';

  @override
  String get catalogClassSpellcastingAbility => 'Habilidad de conjuro';

  @override
  String get catalogClassNoSpells => 'No lanza conjuros';

  @override
  String catalogClassChosenAtLevel(int level) {
    return 'Se elige a nivel $level';
  }

  @override
  String get catalogClassProficiencies => 'Competencias';

  @override
  String get catalogClassStartingEquipment => 'Equipo inicial';

  @override
  String get catalogClassSpellcasting => 'Lanzamiento de conjuros';

  @override
  String get catalogClassResources => 'Recursos';

  @override
  String get catalogClassMulticlassing => 'Multiclase';

  @override
  String get catalogClassSubclasses => 'Subclases';

  @override
  String catalogClassSubclassesFlavored(String flavor) {
    return 'Subclases ($flavor)';
  }

  @override
  String get catalogClassLevelTable => 'Tabla de niveles';

  @override
  String catalogClassTrigger(String trigger) {
    return 'Se activa: $trigger';
  }

  @override
  String catalogClassLevelTrigger(int level, String trigger) {
    return 'Nivel $level · Se activa: $trigger';
  }

  @override
  String get catalogClassProgression => 'Progresión';

  @override
  String get catalogClassRituals => 'Rituales';

  @override
  String get catalogClassMaxSpellLevel => 'Nivel máximo de conjuro';

  @override
  String catalogClassSpellLevelFrom(int spellLevel, int classLevel) {
    return 'nivel $spellLevel desde el nivel $classLevel';
  }

  @override
  String get catalogClassHitPointCost => 'Coste en PG';

  @override
  String catalogClassHitPointCostEntry(int level, int cost) {
    return '$level.º: $cost';
  }

  @override
  String get catalogClassFocus => 'Foco';

  @override
  String get catalogClassNone => 'Ninguno';

  @override
  String catalogClassSkillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count habilidades',
      one: '$count habilidad',
    );
    return '$_temp0';
  }

  @override
  String get catalogClassMaxByTable => 'Máximo según la tabla de niveles';

  @override
  String catalogClassMax(String value) {
    return 'Máximo: $value';
  }

  @override
  String catalogClassRecharge(String value) {
    return 'Se recupera: $value';
  }

  @override
  String get catalogClassProficiencyBonusShort => 'PB';

  @override
  String get catalogClassCantrips => 'Trucos';

  @override
  String catalogClassSlotLevel(int level) {
    return '$levelº';
  }

  @override
  String get catalogFeatureTitle => 'Rasgo';

  @override
  String get catalogItemTitle => 'Objeto';

  @override
  String get catalogItemRarity => 'Rareza';

  @override
  String get catalogItemAttunement => 'Sintonización';

  @override
  String get catalogItemAttunementRequired => 'Requerida';

  @override
  String get catalogItemCost => 'Coste';

  @override
  String get catalogItemWeight => 'Peso';

  @override
  String get catalogItemVersatile => 'Versátil';

  @override
  String get catalogItemMinimumStrength => 'Fuerza mínima';

  @override
  String get catalogItemStealth => 'Sigilo';

  @override
  String get catalogItemDisadvantage => 'Desventaja';

  @override
  String get catalogItemProperties => 'Propiedades';

  @override
  String get catalogItemTool => 'Herramienta';

  @override
  String get catalogItemAmmunition => 'Munición';

  @override
  String get catalogItemReload => 'Recarga';

  @override
  String catalogItemReloadShots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disparos',
      one: '$count disparo',
    );
    return '$_temp0';
  }

  @override
  String get catalogItemMisfire => 'Fallo';

  @override
  String catalogItemMisfireRange(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '1–$max en el d20',
      one: '1 en el d20',
    );
    return '$_temp0';
  }

  @override
  String get catalogItemSpecial => 'Especial';

  @override
  String get catalogItemEffects => 'Efectos';

  @override
  String catalogItemArmorDex(int base) {
    return '$base + mod. Des';
  }

  @override
  String catalogItemArmorDexMax(int base, int max) {
    return '$base + mod. Des (máx. $max)';
  }

  @override
  String get catalogRaceTitle => 'Raza';

  @override
  String get catalogRaceSize => 'Tamaño';

  @override
  String get catalogRaceAge => 'Edad';

  @override
  String get catalogRaceAlignment => 'Alineamiento';

  @override
  String get catalogRaceSizeDescription => 'Descripción del tamaño';

  @override
  String get catalogRaceHeightWeight => 'Altura y peso';

  @override
  String get catalogRaceSubraces => 'Subrazas';

  @override
  String get catalogRaceSubraceOf => 'Subraza de';

  @override
  String get catalogRaceNoOwnTraits => 'Sin rasgos propios.';

  @override
  String get catalogRuleTitle => 'Regla';

  @override
  String get catalogSpellTitle => 'Hechizo';

  @override
  String catalogSpellReaction(String note) {
    return 'Reacción: $note';
  }

  @override
  String get catalogSpellCastingTime => 'Tiempo de lanzamiento';

  @override
  String get catalogSpellDuration => 'Duración';

  @override
  String get catalogSpellSave => 'Salvación';

  @override
  String get catalogSpellAttackType => 'Tipo de ataque';

  @override
  String get catalogSpellConcentration => 'Concentración';

  @override
  String get catalogSpellRitual => 'Ritual';

  @override
  String get catalogSpellComponents => 'Componentes';

  @override
  String catalogSpellRitualOnlyFor(String classes) {
    return 'Solo para $classes';
  }

  @override
  String get catalogSpellClasses => 'Clases';

  @override
  String get catalogSpellTags => 'Etiquetas';

  @override
  String get catalogSpellHigherLevel => 'A niveles superiores';

  @override
  String catalogRollTableRoll(String dice) {
    return 'Tira 1$dice';
  }

  @override
  String get catalogRollTableZeroIsHundred => '00 cuenta como 100';

  @override
  String catalogRollTableTypeResult(int faces) {
    return 'Escribe un resultado de 1 a $faces.';
  }

  @override
  String catalogRollTableResult(int roll) {
    return 'Resultado $roll';
  }

  @override
  String catalogRollTableResultRange(int roll, String range) {
    return 'Resultado $roll ($range)';
  }

  @override
  String get catalogRollTableNoEntry =>
      'La tabla no tiene entrada para este resultado.';

  @override
  String get catalogRollTableSearch => 'Buscar en la tabla';

  @override
  String get catalogRollTableNoMatch => 'Ninguna entrada coincide.';

  @override
  String get catalogCompendiumTag => 'Etiqueta';

  @override
  String get catalogCompendiumCategory => 'Categoría';

  @override
  String get catalogCompendiumGroup => 'Grupo';

  @override
  String get catalogCompendiumGroupSimple => 'Simples';

  @override
  String get catalogCompendiumGroupMartial => 'Marciales';

  @override
  String get catalogCompendiumGroupExotic => 'Exóticas';

  @override
  String get catalogCompendiumGroupFirearm => 'Armas de fuego';

  @override
  String get catalogCompendiumGroupBomb => 'Bombas';

  @override
  String get catalogCompendiumNoSpells => 'No se encontraron hechizos.';

  @override
  String get catalogCompendiumNoItems => 'No se encontraron objetos.';

  @override
  String get catalogCompendiumNoClasses => 'No se encontraron clases.';

  @override
  String get catalogCompendiumNoRaces => 'No se encontraron razas.';

  @override
  String get catalogCompendiumNoBeasts => 'No se encontraron criaturas.';

  @override
  String get catalogCompendiumNoConditions => 'No se encontraron condiciones.';

  @override
  String get catalogCompendiumNoTables =>
      'No hay tablas de tirada. Llegan con los paquetes de contenido.';

  @override
  String get catalogCompendiumNoRules =>
      'No hay reglas. Llegan con los paquetes de contenido.';

  @override
  String catalogCompendiumHitDie(int die) {
    return 'Dado de golpe d$die';
  }

  @override
  String get catalogCompendiumSpellcaster => 'Lanzador de conjuros';

  @override
  String catalogCompendiumSpeed(String speed) {
    return 'Velocidad $speed';
  }

  @override
  String catalogCompendiumEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entradas',
      one: '$count entrada',
    );
    return '$_temp0';
  }

  @override
  String get itemFormName => 'Nombre';

  @override
  String get itemFormNameRequired => 'Escribe un nombre';

  @override
  String get itemFormCategory => 'Categoría';

  @override
  String get itemFormSubcategory => 'Subcategoría (opcional)';

  @override
  String get itemFormRarity => 'Rareza';

  @override
  String get itemFormNoRarity => 'Sin rareza';

  @override
  String get itemFormRequiresAttunement => 'Requiere sintonización';

  @override
  String get itemFormWeight => 'Peso (lb)';

  @override
  String get itemFormCombat => 'Combate';

  @override
  String get itemFormDamage => 'Daño';

  @override
  String get itemFormDamageType => 'Tipo';

  @override
  String get itemFormVersatile => 'Daño versátil';

  @override
  String get itemFormProperties => 'Propiedades (separadas por comas)';

  @override
  String get itemFormRange => 'Alcance (pies)';

  @override
  String get itemFormLongRange => 'Alcance largo';

  @override
  String get itemFormArmor => 'Armadura';

  @override
  String get itemFormBaseAc => 'CA base';

  @override
  String get itemFormMaxDex => 'Máx. Des';

  @override
  String get itemFormMinStrength => 'Fuerza mín.';

  @override
  String get itemFormAddsDexterity => 'Suma el modificador de Destreza';

  @override
  String get itemFormStealthDisadvantage => 'Desventaja en Sigilo';

  @override
  String get itemFormModifiers => 'Modificadores';

  @override
  String get itemFormModifiersHelp =>
      'Se aplican al personaje mientras el objeto está equipado (y sintonizado, si lo requiere).';

  @override
  String get itemFormAddModifier => 'Añadir modificador';

  @override
  String get itemFormText => 'Texto';

  @override
  String get itemFormEffects => 'Efectos (uno por línea)';

  @override
  String get itemFormEffectsHint => '+1 a ataque y daño';

  @override
  String get itemFormDescription => 'Descripción (un párrafo por línea)';

  @override
  String get itemFormInvalidNumber => 'Número no válido';

  @override
  String get itemFormModifierType => 'Tipo';

  @override
  String get itemFormRemoveModifier => 'Quitar modificador';

  @override
  String get itemFormAllSkills => 'Todas las habilidades';

  @override
  String get itemFormAll => 'Todas';

  @override
  String get itemFormTargetSkill => 'Habilidad';

  @override
  String get itemFormTargetSave => 'Salvación';

  @override
  String get itemFormTargetAbility => 'Característica';

  @override
  String get itemFormScore => 'Puntuación';

  @override
  String get itemFormValue => 'Valor';

  @override
  String itemFormCost(String coin) {
    return 'Coste ($coin)';
  }

  @override
  String itemFormValueRange(int min) {
    return 'Entre $min y 30';
  }

  @override
  String get attunementTitle => 'Elige cuál dejar';

  @override
  String attunementBody(int max, String name) {
    return 'Solo puedes estar sintonizado con $max objetos a la vez. Deja uno para sintonizar \"$name\".';
  }

  @override
  String get attunementCancel => 'Cancelar';

  @override
  String get attunementAttuned => 'Objeto sintonizado.';

  @override
  String attunementReplaced(String name, String dropped) {
    return '$name sintonizado; has dejado $dropped.';
  }

  @override
  String levelUpChoicesReplaces(String replaced) {
    return 'Sustituye a $replaced';
  }

  @override
  String levelUpChoicesNamesReplacing(String names, String replaced) {
    return '$names (sustituye a $replaced)';
  }

  @override
  String get levelUpChoicesRaceBackground => 'Raza y trasfondo';

  @override
  String levelUpChoicesClassLevel(String className, int level) {
    return '$className · nivel $level';
  }

  @override
  String levelUpChoicesLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get levelUpChoicesTitle => 'Elecciones';

  @override
  String get levelUpChoicesEmpty =>
      'Aún no has hecho elecciones al subir de nivel.';

  @override
  String get levelUpViewMore => 'Ver más';

  @override
  String get levelUpViewLess => 'Ver menos';

  @override
  String levelUpCost(String cost) {
    return 'Coste: $cost';
  }

  @override
  String levelUpPrerequisite(String text) {
    return 'Requisito: $text';
  }

  @override
  String get levelUpRequirementsUnmet => 'No cumples los requisitos.';

  @override
  String get levelUpStepClass => 'Clase';

  @override
  String get levelUpStepHitPoints => 'Puntos de golpe';

  @override
  String get levelUpStepReview => 'Resumen';

  @override
  String get levelUpStepChoice => 'Elección';

  @override
  String get levelUpTitle => 'Subir de nivel';

  @override
  String levelUpTitleNamed(String name) {
    return 'Subir de nivel · $name';
  }

  @override
  String levelUpStepCounter(int step, int total, String title) {
    return 'Paso $step de $total · $title';
  }

  @override
  String get levelUpBack => 'Atrás';

  @override
  String get levelUpConfirm => 'Confirmar';

  @override
  String get levelUpNext => 'Siguiente';

  @override
  String levelUpHpConPlus(int value) {
    return '+ Con $value';
  }

  @override
  String levelUpHpConMinus(int value) {
    return '− Con $value';
  }

  @override
  String levelUpHpTotal(String con, int total) {
    return '$con = +$total PG';
  }

  @override
  String get levelUpHpTitle => 'Puntos de golpe';

  @override
  String levelUpHpSubtitle(int die) {
    return 'Tira 1d$die y escribe el resultado';
  }

  @override
  String levelUpHpFixedSubtitle(int die) {
    return 'Ganas el valor fijo del d$die';
  }

  @override
  String levelUpHpFixedValue(int value) {
    return 'Valor fijo: $value';
  }

  @override
  String get levelUpHpModePending =>
      'El DM debe aprobar antes el cambio de modo de puntos de golpe.';

  @override
  String levelUpHpRange(int die) {
    return 'Entre 1 y $die';
  }

  @override
  String get levelUpHpRollLabel => 'Puntos de golpe';

  @override
  String levelUpHpRollLabelLevel(int level) {
    return 'Puntos de golpe (nivel $level)';
  }

  @override
  String levelUpHpUseFixed(int value) {
    return 'Usar el valor fijo ($value)';
  }

  @override
  String get levelUpHpFixedHint =>
      'El Manual del jugador permite tomar el valor fijo (mitad del dado + 1) en lugar de tirar.';

  @override
  String get levelUpHpMinimum => 'Mínimo 1 punto de golpe por nivel.';

  @override
  String get levelUpRetry => 'Reintentar';

  @override
  String levelUpClassTitle(int level) {
    return 'Subes a nivel $level';
  }

  @override
  String get levelUpClassPick => 'Elige la clase en la que ganas el nivel.';

  @override
  String levelUpClassGain(String name) {
    return 'Ganas un nivel de $name.';
  }

  @override
  String get levelUpClassAuxiliary => 'Nivel auxiliar';

  @override
  String get levelUpClassAuxiliaryNote =>
      'Un nivel único que se toma una sola vez y cuenta para tu nivel de personaje.';

  @override
  String get levelUpClassFeatures => 'Rasgos que ganas';

  @override
  String get levelUpClassNoFeatures =>
      'No ganas rasgos automáticos en este nivel.';

  @override
  String levelUpFeatureLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String levelUpFeatureSubclassLevel(int level) {
    return 'Subclase · nivel $level';
  }

  @override
  String get levelUpFeatureNoDescription => 'Sin descripción.';

  @override
  String get levelUpClassNew => 'Nueva clase · nivel 1';

  @override
  String levelUpClassLevels(int from, int to) {
    return 'Nivel $from → $to';
  }

  @override
  String levelUpClassPrerequisites(String text) {
    return 'Requisitos: $text';
  }

  @override
  String get levelUpChoiceReplaceOptional =>
      'Puedes sustituir una elección anterior (opcional).';

  @override
  String levelUpChoiceReplaceTag(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Opcional: sustituye hasta $count',
      one: 'Opcional: sustituye una',
    );
    return '$_temp0';
  }

  @override
  String levelUpChoiceCount(int count, int needed) {
    return '$count de $needed';
  }

  @override
  String levelUpChoiceLanguage(int number) {
    return 'Idioma $number';
  }

  @override
  String levelUpChoiceTool(int number) {
    return 'Herramienta $number';
  }

  @override
  String levelUpChoiceOther(int number) {
    return 'Elección $number';
  }

  @override
  String get levelUpChoiceReplaceKnown => 'Sustituir uno conocido';

  @override
  String get levelUpChoiceReplaceHint =>
      'Opcional: cambia una elección anterior por otra nueva (eliges una más).';

  @override
  String get levelUpChoiceNothingNew =>
      'No hay nada nuevo que elegir en este nivel.';

  @override
  String get levelUpChoiceNoOptions => 'No hay opciones disponibles.';

  @override
  String get levelUpChoiceSearch => 'Buscar';

  @override
  String get levelUpChoiceAll => 'Todos';

  @override
  String get levelUpChoiceNoMatch => 'Ninguna opción coincide.';

  @override
  String get levelUpImprovementTab => 'Mejora';

  @override
  String get levelUpFeatTab => 'Dote';

  @override
  String get levelUpFeatOrOptionTab => 'Dote u opción';

  @override
  String levelUpAsiHint(int max) {
    return '+2 a una característica o +1 a dos (máximo $max).';
  }

  @override
  String levelUpAsiTotal(int total, int points) {
    return 'Puntos repartidos: $total de $points';
  }

  @override
  String levelUpAsiCap(int max) {
    return 'máx. $max';
  }

  @override
  String get levelUpAsiRemove => 'Quitar un punto';

  @override
  String get levelUpAsiAdd => 'Añadir un punto';

  @override
  String get levelUpFeatNone => 'No hay dotes disponibles en esta partida.';

  @override
  String get levelUpFeatGroupFeats => 'Dotes';

  @override
  String get levelUpFeatGroupClassOptions => 'Opciones de clase';

  @override
  String levelUpFeatGroupClassOptionsNamed(String name) {
    return 'Opciones de clase · $name';
  }

  @override
  String levelUpFeatRaises(String name, int amount) {
    return '$name sube +$amount a:';
  }

  @override
  String levelUpFeatLosesSaves(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salvaciones',
      one: '1 salvación',
    );
    return 'Con $name pierdes la competencia en $_temp0:';
  }

  @override
  String levelUpReviewReplaces(String replaced) {
    return 'sustituye a $replaced';
  }

  @override
  String get levelUpReviewUnset => 'Sin elegir';

  @override
  String levelUpReviewSubtitle(int level) {
    return 'Revisa tus elecciones antes de subir a nivel $level.';
  }

  @override
  String get levelUpReviewNothingOptional => 'Nada (opcional)';

  @override
  String get levelUpReviewNoReplacement => 'Sin sustituir (opcional)';

  @override
  String get levelUpReviewPrepareNote =>
      'Al confirmar se abre \"Preparar conjuros\" para revisar los conjuros preparados con tu nuevo nivel.';

  @override
  String get levelUpReviewNewFeatures => 'Rasgos nuevos';

  @override
  String get levelUpReviewEdit => 'Editar';

  @override
  String get wizardStepName => 'Nombre';

  @override
  String get wizardStepRace => 'Raza';

  @override
  String get wizardStepClass => 'Clase';

  @override
  String get wizardStepAbilities => 'Características';

  @override
  String get wizardStepBackground => 'Trasfondo y competencias';

  @override
  String get wizardStepPersonality => 'Personalidad';

  @override
  String get wizardStepOrigin => 'Elecciones de raza y trasfondo';

  @override
  String get wizardStepStarterFeat => 'Dote inicial';

  @override
  String get wizardStepEquipment => 'Equipo';

  @override
  String get wizardStepSpells => 'Hechizos';

  @override
  String get wizardStepReview => 'Revisión';

  @override
  String wizardStepError(String step, String error) {
    return '$step: $error';
  }

  @override
  String get wizardTitle => 'Nuevo personaje';

  @override
  String get wizardDiscardTitle => '¿Descartar el personaje?';

  @override
  String get wizardDiscardBody => 'Se perderán los datos que has introducido.';

  @override
  String get wizardDiscardKeep => 'Seguir editando';

  @override
  String get wizardDiscardConfirm => 'Descartar';

  @override
  String wizardStepCounter(int step, int total, String title) {
    return 'Paso $step de $total · $title';
  }

  @override
  String get wizardBack => 'Atrás';

  @override
  String get wizardCreate => 'Crear personaje';

  @override
  String get wizardNext => 'Siguiente';

  @override
  String wizardAbilitiesPointsLeft(int left, int budget) {
    return 'Puntos restantes: $left / $budget';
  }

  @override
  String wizardAbilitiesAssignArray(String values) {
    return 'Asigna $values una sola vez cada valor.';
  }

  @override
  String wizardAbilitiesRollHelp(String dice) {
    return 'Tira $dice seis veces y escribe los totales, o usa el dado virtual.';
  }

  @override
  String wizardAbilitiesRollHelpDrop(String dice, int drop) {
    String _temp0 = intl.Intl.pluralLogic(
      drop,
      locale: localeName,
      other: 'los $drop dados menores',
      one: 'el dado menor',
    );
    return 'Tira $dice seis veces, descarta $_temp0 de cada tirada y escribe los totales, o usa el dado virtual.';
  }

  @override
  String wizardAbilitiesSorted(String values) {
    return 'Valores ordenados: $values. Asigna cada uno una sola vez.';
  }

  @override
  String wizardAbilitiesRacialApplied(String bonuses) {
    return 'Bonos raciales aplicados: $bonuses';
  }

  @override
  String get wizardAbilitiesSubtract => 'Restar';

  @override
  String get wizardAbilitiesAdd => 'Sumar';

  @override
  String wizardAbilitiesRaceBonus(String bonus) {
    return ' · raza $bonus';
  }

  @override
  String wizardAbilitiesRollLabel(int number) {
    return 'Característica: tirada $number';
  }

  @override
  String wizardAbilitiesRoll(int number) {
    return 'Tirada $number';
  }

  @override
  String wizardAbilitiesRollRange(int min, int max) {
    return '$min a $max';
  }

  @override
  String get wizardAbilitiesRollAll => 'Tirar las seis';

  @override
  String get wizardRetry => 'Reintentar';

  @override
  String get wizardNameLabel => 'Nombre del personaje';

  @override
  String get wizardAlignmentLabel => 'Alineamiento (opcional)';

  @override
  String get wizardAlignmentNone => 'Sin definir';

  @override
  String get wizardOwnerLabel => 'Para';

  @override
  String get wizardOwnerNpc => 'PNJ (sin jugador)';

  @override
  String wizardRaceSpeed(String speed) {
    return 'Velocidad $speed';
  }

  @override
  String get wizardSubrace => 'Subraza';

  @override
  String get wizardRacialBonuses => 'Aplicar bonos raciales';

  @override
  String get wizardRacialBonusesHint => 'Se suman a las puntuaciones base.';

  @override
  String get wizardClassStartLevel => 'Nivel inicial: 1';

  @override
  String get wizardHpModeTitle => 'Puntos de golpe al subir de nivel';

  @override
  String wizardClassHitDie(int die) {
    return 'Dado de golpe d$die';
  }

  @override
  String get wizardClassCasts => 'Lanza conjuros';

  @override
  String wizardClassCastsWith(String ability) {
    return 'Lanza conjuros ($ability)';
  }

  @override
  String get wizardClassNoCast => 'No lanza conjuros';

  @override
  String wizardClassSaves(String saves) {
    return 'Salvaciones: $saves';
  }

  @override
  String wizardClassSkills(int count) {
    return 'Habilidades a elegir: $count';
  }

  @override
  String get wizardSubclass => 'Subclase';

  @override
  String get wizardOriginNothing => 'No hay nada que elegir.';

  @override
  String get wizardStarterFeatTitle => 'Dote inicial';

  @override
  String get wizardStarterFeatSubtitle =>
      'La campaña permite empezar con una dote inicial. Es opcional: puedes seguir sin elegir ninguna.';

  @override
  String get wizardStarterFeatNone =>
      'No hay dotes iniciales disponibles para este personaje.';

  @override
  String get wizardSpellsPickCantrips => 'Elegir trucos';

  @override
  String get wizardSpellsPickBook => 'Elegir hechizos del libro';

  @override
  String get wizardSpellsPick => 'Elegir hechizos';

  @override
  String wizardSpellsCounter(String title, int count, int max) {
    return '$title $count/$max';
  }

  @override
  String get wizardSpellsDetail => 'Ver detalle';

  @override
  String get wizardSpellsCantrips => 'Trucos';

  @override
  String get wizardSpellsBook => 'Libro de hechizos';

  @override
  String get wizardSpellsSpells => 'Hechizos';

  @override
  String get wizardSpellsBookHint =>
      'Copias estos hechizos a tu libro; de ellos preparas solo algunos.';

  @override
  String wizardSpellsPrepared(int count, int max) {
    return 'Preparados $count/$max';
  }

  @override
  String get wizardSpellsPreparedHint =>
      'Nivel de mago + modificador de Inteligencia (mínimo 1).';

  @override
  String get wizardSpellsPickFirst => 'Elige primero los hechizos del libro.';

  @override
  String get wizardPersonalityWrite =>
      'Escribe dos rasgos de personalidad, un ideal, un vínculo y un defecto.';

  @override
  String wizardPersonalityRoll(String name) {
    return 'Tira o elige en las tablas de $name, o escribe tu propio texto.';
  }

  @override
  String get wizardPersonalityDetail => 'Detalle del trasfondo';

  @override
  String wizardPersonalityRollDie(int sides) {
    return 'Tirar d$sides';
  }

  @override
  String wizardPersonalityTrait(int number) {
    return 'Rasgo $number';
  }

  @override
  String get wizardBackgroundLabel => 'Trasfondo';

  @override
  String get wizardBackgroundNone => 'Sin trasfondo';

  @override
  String wizardBackgroundSkills(String skills) {
    return 'Habilidades del trasfondo: $skills';
  }

  @override
  String get wizardBackgroundEquipment => 'Equipo';

  @override
  String get wizardClassSkillsTitle => 'Habilidades de clase';

  @override
  String wizardClassSkillsCounter(int count, int max) {
    return 'Habilidades de clase $count/$max';
  }

  @override
  String wizardClassSkillsDeltaMinus(int count) {
    return 'Tu dote inicial resta $count a las habilidades de clase';
  }

  @override
  String wizardClassSkillsDeltaPlus(int count) {
    return 'Tu dote inicial suma $count a las habilidades de clase';
  }

  @override
  String get wizardSkillFromBackground => 'Del trasfondo';

  @override
  String wizardSkillAbility(String ability) {
    return 'Característica: $ability';
  }

  @override
  String get wizardLanguagesTitle => 'Idiomas';

  @override
  String get wizardLanguagesNone =>
      'Tu raza y trasfondo no te dan idiomas adicionales';

  @override
  String wizardLanguagesCounter(int count, int max) {
    return 'Idiomas a elegir $count/$max';
  }

  @override
  String wizardLanguagesRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te quedan $count idiomas por elegir',
      one: 'Te queda 1 idioma por elegir',
    );
    return '$_temp0';
  }

  @override
  String get wizardLanguagesStandard => 'Estándar';

  @override
  String get wizardLanguagesExotic => 'Exóticos';

  @override
  String get wizardLanguageFromRace => 'De la raza';

  @override
  String get wizardReviewPlayer => 'Jugador';

  @override
  String get wizardReviewNpc => 'PNJ';

  @override
  String get wizardReviewOtherPlayer => 'Otro jugador';

  @override
  String wizardReviewFor(String owner) {
    return 'Para: $owner';
  }

  @override
  String get wizardReviewNoRacial => 'Sin bonos raciales';

  @override
  String get wizardReviewLevelOne => 'Nivel 1';

  @override
  String wizardReviewBackground(String name) {
    return 'Trasfondo: $name';
  }

  @override
  String get wizardReviewBackgroundNone => 'ninguno';

  @override
  String wizardReviewSkills(String skills) {
    return 'Habilidades: $skills';
  }

  @override
  String wizardReviewLanguages(String languages) {
    return 'Idiomas: $languages';
  }

  @override
  String get wizardReviewPersonalityIncomplete =>
      'Incompleta (puedes completarla en la hoja)';

  @override
  String get wizardReviewNoStarterFeat => 'Sin dote inicial';

  @override
  String get wizardReviewNoEquipment => 'Sin equipo inicial';

  @override
  String wizardReviewTrinket(String name) {
    return 'Baratija: $name';
  }

  @override
  String wizardReviewGold(String amount) {
    return 'Oro inicial: $amount po';
  }

  @override
  String get wizardReviewNoSpells => 'Sin hechizos elegidos';

  @override
  String wizardReviewInBook(String name) {
    return '$name (en el libro)';
  }

  @override
  String wizardReviewOriginLine(String name, String picks) {
    return '$name: $picks';
  }

  @override
  String get wizardReviewNotes => 'Notas (opcional)';

  @override
  String get wizardReviewEdit => 'Editar';

  @override
  String wizardEquipmentIfProficient(String text) {
    return '$text (si eres competente)';
  }

  @override
  String wizardEquipmentOr(String list, String last) {
    return '$list o $last';
  }

  @override
  String wizardEquipmentQuantity(int quantity) {
    return 'Cantidad: $quantity';
  }

  @override
  String get wizardEquipmentInitial => 'Equipo inicial';

  @override
  String get wizardEquipmentInitialHint =>
      'Lo que te dan tu clase y tu trasfondo con las elecciones de arriba.';

  @override
  String get wizardEquipmentComplete =>
      'Completa las elecciones para ver tu equipo.';

  @override
  String get wizardEquipmentFromClass => 'De la clase';

  @override
  String get wizardEquipmentFromBackground => 'Del trasfondo';

  @override
  String wizardEquipmentGoldAmount(String amount) {
    return '$amount po';
  }

  @override
  String get wizardEquipmentGold => 'Oro inicial';

  @override
  String get wizardEquipmentChoices => 'Elecciones';

  @override
  String wizardEquipmentChoicesCounter(int done, int total) {
    return 'Elecciones $done de $total';
  }

  @override
  String wizardEquipmentPick(int count, String category) {
    return 'Elegir $count: $category';
  }

  @override
  String wizardEquipmentPicked(String names, int count, int max) {
    return '$names ($count/$max)';
  }

  @override
  String get wizardEquipmentDone => 'Listo';

  @override
  String wizardEquipmentDoneCount(int count) {
    return 'Listo ($count)';
  }

  @override
  String get wizardEquipmentNoKit =>
      'No tienes competencia con ningún kit todavía.';

  @override
  String wizardEquipmentCategoryCounter(int choose, int picked) {
    return 'Elige $choose: $picked de $choose';
  }

  @override
  String wizardEquipmentGoldRoll(String dice) {
    return 'Tira $dice y escribe el resultado';
  }

  @override
  String wizardEquipmentGoldBetween(int min, int max) {
    return 'Entre $min y $max';
  }

  @override
  String wizardEquipmentGoldRange(int min, int max) {
    return 'La tirada va de $min a $max';
  }

  @override
  String wizardEquipmentGoldPreview(int multiplier, int total) {
    return '× $multiplier = $total po';
  }

  @override
  String get wizardEquipmentKeepBackground =>
      'Conservar el equipo del trasfondo';

  @override
  String get wizardEquipmentTrinket => 'Baratija';

  @override
  String get wizardEquipmentTrinketHint =>
      'Opcional: un objeto curioso con el que empieza tu personaje.';

  @override
  String get wizardEquipmentTrinketRoll => 'Tira 1d100 y escribe el resultado';

  @override
  String wizardEquipmentTrinketBetween(int min, int max) {
    return 'Entre $min y $max';
  }

  @override
  String get wizardEquipmentTrinketDescribe => 'Describe tu baratija';

  @override
  String wizardEquipmentTrinketHelper(String name) {
    return 'Se añade al inventario como \"$name\".';
  }

  @override
  String get wizardEquipmentTrinketNone => 'Sin baratija';

  @override
  String get wizardEquipmentAddItem => 'Añadir objeto';

  @override
  String wizardEquipmentAdded(String name) {
    return 'Añadido: $name';
  }

  @override
  String get wizardEquipmentIntroStructured =>
      'Elige el equipo inicial o tira el oro inicial. Puedes añadir más objetos abajo.';

  @override
  String get wizardEquipmentIntroFree =>
      'Opcional: añade ahora el equipo inicial o hazlo más tarde desde el inventario.';

  @override
  String get wizardEquipmentModeKit => 'Equipo de clase y trasfondo';

  @override
  String get wizardEquipmentClass => 'Equipo de clase';

  @override
  String get wizardEquipmentBackground => 'Equipo de trasfondo';

  @override
  String get wizardEquipmentOthers => 'Otros objetos';

  @override
  String get wizardEquipmentOthersHint =>
      'Objetos que añades tú, además del equipo inicial.';

  @override
  String get wizardEquipmentNoOthers => 'Ningún objeto añadido.';

  @override
  String get wizardEquipmentSubtract => 'Restar';

  @override
  String get wizardEquipmentAdd => 'Sumar';

  @override
  String get wizardEquipmentRemove => 'Quitar';

  @override
  String get wizardEquipmentAddAnother => 'Añadir otro objeto';

  @override
  String criticalDamageRollCriticalLabel(String label) {
    return '$label (crítico)';
  }

  @override
  String criticalDamageRollRoll(String expression) {
    return 'Tirar $expression';
  }

  @override
  String get criticalDamageRollCritical => 'Crítico';

  @override
  String get criticalDamageRollTooltip =>
      'Golpe crítico: se duplican los dados';

  @override
  String get layOnHandsTargetTitle => '¿A quién curas?';

  @override
  String get layOnHandsTargetError =>
      'No se pudo cargar el grupo. Escribe el nombre abajo.';

  @override
  String get layOnHandsTargetOther => 'Otra criatura';

  @override
  String get layOnHandsTargetConfirm => 'Curar';

  @override
  String get spellbookCantrip => 'Truco';

  @override
  String get arcaneRecoveryTitle => 'Recuperación arcana';

  @override
  String arcaneRecoveryDialogSelected(int sum, int budget) {
    return 'Niveles seleccionados: $sum / $budget';
  }

  @override
  String arcaneRecoveryDialogNoSlots(int max) {
    return 'No tienes espacios de nivel $max o inferior.';
  }

  @override
  String arcaneRecoveryDialogSlot(int level, int used) {
    return 'Nivel $level (gastados $used)';
  }

  @override
  String get arcaneRecoveryDialogLess => 'Menos';

  @override
  String get arcaneRecoveryDialogMore => 'Más';

  @override
  String get arcaneRecoveryDialogCancel => 'Cancelar';

  @override
  String get arcaneRecoveryDialogConfirm => 'Recuperar';

  @override
  String get catalogFormatAbilityStr => 'Fuerza';

  @override
  String get catalogFormatAbilityDex => 'Destreza';

  @override
  String get catalogFormatAbilityCon => 'Constitución';

  @override
  String get catalogFormatAbilityInt => 'Inteligencia';

  @override
  String get catalogFormatAbilityWis => 'Sabiduría';

  @override
  String get catalogFormatAbilityCha => 'Carisma';

  @override
  String get catalogFormatRarityCommon => 'Común';

  @override
  String get catalogFormatRarityUncommon => 'Poco común';

  @override
  String get catalogFormatRarityRare => 'Rara';

  @override
  String get catalogFormatRarityVeryRare => 'Muy rara';

  @override
  String get catalogFormatRarityLegendary => 'Legendaria';

  @override
  String get catalogFormatRarityArtifact => 'Artefacto';

  @override
  String get catalogFormatRarityVaries => 'Variable';

  @override
  String get catalogFormatCantrip => 'Truco';

  @override
  String catalogFormatSpellLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get catalogFormatRuleCategoryVariant => 'Variante';

  @override
  String get catalogFormatRuleCategoryMulticlassing => 'Multiclase';

  @override
  String get catalogFormatRuleCategoryEquipment => 'Equipo';

  @override
  String get catalogFormatRuleCategoryGeneral => 'General';

  @override
  String get catalogFormatRuleCategoryCombat => 'Combate';

  @override
  String get catalogFormatRuleCategorySpellcasting => 'Magia';

  @override
  String get catalogFormatRuleCategoryAdventuring => 'Aventura';

  @override
  String get catalogFormatProgressionFull => 'Completo';

  @override
  String get catalogFormatProgressionHalf => 'Medio';

  @override
  String get catalogFormatProgressionThird => 'Un tercio';

  @override
  String get catalogFormatProgressionPact => 'Magia de pacto';

  @override
  String get catalogFormatProgressionTable => 'Tabla propia';

  @override
  String get catalogFormatProgressionHitPoints =>
      'Sin espacios: cuesta puntos de golpe';

  @override
  String get catalogFormatProgressionRitualsOnly =>
      'Sin espacios: solo rituales';

  @override
  String get catalogFormatPreparationPrepared => 'Preparados';

  @override
  String get catalogFormatPreparationKnown => 'Conocidos';

  @override
  String get catalogFormatRechargeLongRest => 'Descanso largo';

  @override
  String get catalogFormatRechargeShortRest => 'Descanso corto';

  @override
  String get catalogFormatRechargeDawn => 'Al amanecer';

  @override
  String get catalogFormatRechargeInitiative => 'Al tirar iniciativa';

  @override
  String get catalogFormatRechargeNone => 'No se recupera';

  @override
  String get catalogFormatMaxProficiency => 'Bonificador de competencia';

  @override
  String catalogFormatMaxAbilityMod(String ability) {
    return 'Mod. de $ability';
  }

  @override
  String get catalogFormatMaxClassLevel => 'Nivel de la clase';

  @override
  String catalogFormatSpeedTags(String speed, String tags) {
    return '$speed ($tags)';
  }

  @override
  String measureFeet(String value) {
    return '$value pies';
  }

  @override
  String measureMeters(String value) {
    return '$value m';
  }

  @override
  String measurePounds(String value) {
    return '$value lb';
  }

  @override
  String measureKilograms(String value) {
    return '$value kg';
  }

  @override
  String catalogFormatSpeedBurrow(String distance) {
    return 'excavar $distance';
  }

  @override
  String catalogFormatSpeedClimb(String distance) {
    return 'trepar $distance';
  }

  @override
  String catalogFormatSpeedFly(String distance) {
    return 'volar $distance';
  }

  @override
  String catalogFormatSpeedSwim(String distance) {
    return 'nadar $distance';
  }

  @override
  String get itemModifierKindAbilityBonus => 'Bonus a característica';

  @override
  String get itemModifierKindAbilitySet => 'Fijar característica';

  @override
  String get itemModifierKindSaveBonus => 'Bonus a salvación';

  @override
  String get itemModifierKindSkillBonus => 'Bonus a habilidad';

  @override
  String get itemModifierKindArmorClassBonus => 'Bonus a CA';

  @override
  String get itemModifierKindAttackBonus => 'Bonus de ataque';

  @override
  String get itemModifierKindDamageBonus => 'Bonus de daño';

  @override
  String get itemModifierKindSpeedBonus => 'Velocidad';

  @override
  String get itemModifierKindHitPointsMaxBonus => 'PG máximos';

  @override
  String get itemModifierKindInitiativeBonus => 'Iniciativa';

  @override
  String itemModifierAbilityBonus(String value, String ability) {
    return '$value $ability';
  }

  @override
  String itemModifierAbilityBonusAny(String value) {
    return '$value a una característica';
  }

  @override
  String itemModifierAbilitySet(String ability, int value) {
    return '$ability $value';
  }

  @override
  String itemModifierAbilitySetAny(int value) {
    return 'Característica $value';
  }

  @override
  String itemModifierSaveBonusAll(String value) {
    return '$value a todas las salvaciones';
  }

  @override
  String itemModifierSaveBonus(String value, String ability) {
    return '$value a la salvación de $ability';
  }

  @override
  String itemModifierSkillBonusAll(String value) {
    return '$value a todas las habilidades';
  }

  @override
  String itemModifierSkillBonus(String value, String skill) {
    return '$value $skill';
  }

  @override
  String itemModifierArmorClassBonus(String value) {
    return '$value CA';
  }

  @override
  String itemModifierAttackBonus(String value) {
    return '$value a las tiradas de ataque';
  }

  @override
  String itemModifierDamageBonus(String value) {
    return '$value al daño';
  }

  @override
  String itemModifierSpeedBonus(String distance) {
    return '$distance de velocidad';
  }

  @override
  String itemModifierHitPointsMaxBonus(String value) {
    return '$value PG máximos';
  }

  @override
  String itemModifierInitiativeBonus(String value) {
    return '$value a la iniciativa';
  }

  @override
  String itemModifierResourceMaxBonus(String value, String resource) {
    return '$value a los usos máximos de $resource';
  }

  @override
  String get itemModifierAnyResource => 'un recurso';

  @override
  String get itemFactsRarity => 'Rareza';

  @override
  String get itemFactsAttunement => 'Sintonización';

  @override
  String get itemFactsAttunementRequired => 'Requerida';

  @override
  String get itemFactsWeight => 'Peso';

  @override
  String get itemFactsDamage => 'Daño';

  @override
  String get itemFactsVersatile => 'Versátil';

  @override
  String get itemFactsRange => 'Alcance';

  @override
  String get itemFactsProperties => 'Propiedades';

  @override
  String get itemFactsArmorClass => 'Clase de armadura';

  @override
  String get itemFactsMinStrength => 'Fuerza mínima';

  @override
  String get itemFactsStealth => 'Sigilo';

  @override
  String get itemFactsStealthDisadvantage => 'Desventaja';

  @override
  String itemFactsArmorDex(int base) {
    return '$base + mod. Des';
  }

  @override
  String itemFactsArmorDexMax(int base, int max) {
    return '$base + mod. Des (máx. $max)';
  }

  @override
  String get itemExtrasAttunement => 'Sintonización';

  @override
  String itemExtrasArmorClass(int value) {
    return 'CA $value';
  }

  @override
  String catalogFormatExpandedList(String subclass) {
    return 'Lista ampliada: $subclass';
  }

  @override
  String classPanelsGroupTitle(String name, int level) {
    return '$name (nivel $level)';
  }

  @override
  String concentrationWho(String name) {
    return '$name: ';
  }

  @override
  String concentrationLost(String spell) {
    return 'Pierdes la concentración en $spell.';
  }

  @override
  String get concentrationTitle => 'Concentración';

  @override
  String concentrationTitleOf(String name) {
    return 'Concentración de $name';
  }

  @override
  String concentrationSavePrompt(int dc, String spell) {
    return '¿Superaste la salvación de Constitución (CD $dc)?\nEstás concentrado en $spell.';
  }

  @override
  String get concentrationSaveRoll => 'Tirar salvación';

  @override
  String get concentrationNo => 'No';

  @override
  String get concentrationYes => 'Sí';

  @override
  String concentrationSaveLabel(int dc) {
    return 'Salvación de Constitución (CD $dc)';
  }

  @override
  String concentrationHeld(int total, int dc, String spell) {
    return '$total contra CD $dc: mantienes la concentración en $spell.';
  }

  @override
  String get concentrationReplaceTitle => 'Cambiar de concentración';

  @override
  String concentrationReplaceBody(String name) {
    return 'Dejarás de concentrarte en $name.';
  }

  @override
  String get concentrationCancel => 'Cancelar';

  @override
  String get concentrationContinue => 'Continuar';

  @override
  String get recoveryArcane => 'Recuperación arcana';

  @override
  String get recoveryNatural => 'Recuperación natural';

  @override
  String recoveryReminderPrompt(String label) {
    return '¿Usar $label?';
  }

  @override
  String get recoveryReminderUse => 'Usar';

  @override
  String recoveryReminderApplied(String label) {
    return '$label aplicada.';
  }

  @override
  String slotTriggerRoll(String dice) {
    return 'Tirar $dice';
  }

  @override
  String slotTriggerOpenTable(String table) {
    return 'Tirar en $table';
  }

  @override
  String slotTriggerRestore(String name) {
    return 'Recuperar $name';
  }

  @override
  String slotTriggerRestored(String name) {
    return '$name: uso recuperado.';
  }

  @override
  String get slotTriggerDismiss => 'Cerrar';

  @override
  String get combatOffline => 'Sin conexión. No se ha cambiado nada.';

  @override
  String numberPromptMinOnly(int min) {
    return 'Introduce un número de $min en adelante.';
  }

  @override
  String numberPromptRange(int min, int max) {
    return 'Introduce un número entre $min y $max.';
  }

  @override
  String get numberPromptCancel => 'Cancelar';

  @override
  String get numberPromptConfirm => 'Aceptar';

  @override
  String get featureInfoTooltip => 'Ver rasgo';

  @override
  String get combatRowsViewMore => 'Ver más';

  @override
  String get combatRowsNoDescription => 'Sin descripción.';

  @override
  String combatUndoChangedSince(String name) {
    return '$name ha cambiado desde entonces: no se deshace.';
  }

  @override
  String combatUndoDone(String message) {
    return 'Deshecho: $message.';
  }

  @override
  String get combatUndoAction => 'Deshacer';

  @override
  String combatUndoDamage(int amount, String name) {
    return '−$amount PG a $name';
  }

  @override
  String combatUndoHeal(int amount, String name) {
    return '+$amount PG a $name';
  }

  @override
  String combatUndoTemporary(String change, int amount, String name) {
    String _temp0 = intl.Intl.selectLogic(change, {
      'gain': '+$amount PG temporales a $name',
      'other': '−$amount PG temporales a $name',
    });
    return '$_temp0';
  }

  @override
  String get combatStatusConditions => 'Condiciones';

  @override
  String get combatStatusTitle => 'Estado';

  @override
  String get combatStatusArmorClass => 'Clase de Armadura';

  @override
  String get combatStatusInitiative => 'Iniciativa';

  @override
  String get combatStatusRollInitiative => 'Tirar iniciativa';

  @override
  String get combatStatusSpeed => 'Velocidad';

  @override
  String get combatStatusPassivePerception => 'Percepción pasiva';

  @override
  String get combatStatusProficiencyBonus => 'Bonificador de competencia';

  @override
  String get combatStatusInspiration => 'Inspiración';

  @override
  String get combatStatusInspirationRemove => 'Quitar un punto de inspiración';

  @override
  String get combatStatusInspirationGive => 'Dar un punto de inspiración';

  @override
  String get combatStatusInspirationSpend => 'Gastar: ventaja';

  @override
  String get combatStatusInspirationSpent =>
      'Inspiración gastada: tu próxima tirada va con ventaja.';

  @override
  String get attacksTitle => 'Ataques';

  @override
  String get attacksHoldHint =>
      'Mantén pulsado \"Tirar ataque\" para ventaja o desventaja.';

  @override
  String attacksRollLabel(String name) {
    return 'Ataque: $name';
  }

  @override
  String attacksRollLabelPower(String name, String power) {
    return 'Ataque: $name ($power)';
  }

  @override
  String get attacksModeNormal => 'Normal';

  @override
  String get attacksModeAdvantage => 'Con ventaja';

  @override
  String get attacksModeDisadvantage => 'Con desventaja';

  @override
  String attacksRange(String range) {
    return 'Alcance $range';
  }

  @override
  String get attacksRollAttack => 'Tirar ataque';

  @override
  String attacksDamageTitle(String name) {
    return 'Daño: $name';
  }

  @override
  String get attacksNoDamage => 'Sin daño';

  @override
  String attacksNaturalWeapon(String notes) {
    return 'Arma natural · $notes';
  }

  @override
  String attacksCriticalRange(int range) {
    return 'Crítico con $range-20';
  }

  @override
  String attacksPowerTooltip(String source, int penalty, int bonus) {
    return '$source: −$penalty al ataque, +$bonus al daño';
  }

  @override
  String attacksVersatile(String dice) {
    return 'Versátil ($dice)';
  }

  @override
  String get attacksCritical => 'Crítico';

  @override
  String attacksDamageLabel(String mode, String name, String power) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'critical': 'Daño: $name (crítico)',
      'both': 'Daño: $name (crítico) ($power)',
      'power': 'Daño: $name ($power)',
      'other': 'Daño: $name',
    });
    return '$_temp0';
  }

  @override
  String get attacksRollDamage => 'Tirar daño';

  @override
  String companionCount(int count, int max) {
    return '$count de $max compañeros';
  }

  @override
  String companionBudgetMax(String value) {
    return 'VD total máx. $value';
  }

  @override
  String get companionAdd => 'Añadir compañero';

  @override
  String get companionAnimalTitle => 'Compañero animal';

  @override
  String get companionTitle => 'Compañero';

  @override
  String companionPickBeast(String feature, String filter) {
    return '$feature: elige una bestia ($filter).';
  }

  @override
  String companionPickCreature(String feature) {
    return '$feature: elige una criatura de la lista.';
  }

  @override
  String get companionChoose => 'Elegir compañero';

  @override
  String companionJoined(String name) {
    return '$name se une al grupo.';
  }

  @override
  String get companionSentToDm => 'Enviado al DM para aprobación';

  @override
  String companionNowYours(String name) {
    return '$name es ahora tu compañero.';
  }

  @override
  String get companionRetry => 'Reintentar';

  @override
  String companionBeastsOf(String filter) {
    return 'Bestias de $filter.';
  }

  @override
  String get companionNoBeasts => 'No hay bestias que cumplan el filtro.';

  @override
  String companionCr(String value) {
    return 'VD $value';
  }

  @override
  String companionAc(int value) {
    return 'CA $value';
  }

  @override
  String companionHp(int value) {
    return '$value PG';
  }

  @override
  String companionBudgetLeft(String value) {
    return 'VD disponible: $value.';
  }

  @override
  String get companionNameTitle => 'Nombre del compañero';

  @override
  String companionNameTitleOf(String beast) {
    return 'Tu $beast';
  }

  @override
  String get companionNameLabel => 'Nombre';

  @override
  String get companionCancel => 'Cancelar';

  @override
  String get companionSave => 'Guardar';

  @override
  String get companionAmountInvalid => 'Escribe una cantidad mayor que 0.';

  @override
  String get companionRenamed => 'Compañero renombrado.';

  @override
  String get companionRemoveTitle => 'Quitar compañero';

  @override
  String companionRemoveBody(String companion, String name) {
    return '$companion deja de acompañar a $name.';
  }

  @override
  String get companionRemove => 'Quitar';

  @override
  String get companionRemoved => 'Compañero quitado.';

  @override
  String companionCardTitle(String name) {
    return 'Compañero: $name';
  }

  @override
  String get companionOptions => 'Opciones del compañero';

  @override
  String get companionRename => 'Renombrar';

  @override
  String get companionChangeBeast => 'Cambiar bestia';

  @override
  String get companionChangeCreature => 'Cambiar criatura';

  @override
  String get companionBeastMissing => 'La bestia ya no está en el catálogo.';

  @override
  String companionMaxHp(String name) {
    return 'PG máximos de $name';
  }

  @override
  String get companionDamage => 'Daño al compañero';

  @override
  String get companionAmount => 'Daño / curación';

  @override
  String get companionHeal => 'Curar al compañero';

  @override
  String get companionAcShort => 'CA';

  @override
  String companionAcOf(String name) {
    return 'CA de $name';
  }

  @override
  String get companionPassivePerception => 'Percepción pasiva';

  @override
  String get companionSaves => 'Salvaciones';

  @override
  String companionSaveOf(String ability) {
    return 'Salvación de $ability';
  }

  @override
  String get companionSkills => 'Habilidades';

  @override
  String get companionActions => 'Acciones';

  @override
  String get companionLevelFeatures => 'Mejoras por nivel';

  @override
  String companionLevelFeature(int level) {
    return 'Nivel $level';
  }

  @override
  String companionAttackOf(String name) {
    return '$name: ataque';
  }

  @override
  String companionDamageText(String value) {
    return 'daño $value';
  }

  @override
  String companionDamageBonusOf(String name) {
    return '$name: bonificador de daño';
  }

  @override
  String get restShortDone => 'Descanso corto realizado.';

  @override
  String get restLongTitle => 'Descanso largo';

  @override
  String restLongMessage(String variant, String source) {
    String _temp0 = intl.Intl.selectLogic(variant, {
      'all': 'Se recuperarán los puntos de golpe, los espacios de conjuro y los recursos que se recargan con un descanso largo, y todos los dados de golpe.',
      'source':
          'Se recuperarán los puntos de golpe, los espacios de conjuro y los recursos que se recargan con un descanso largo, y todos los dados de golpe ($source).',
      'other': 'Se recuperarán los puntos de golpe, los espacios de conjuro y los recursos que se recargan con un descanso largo.',
    });
    return '$_temp0';
  }

  @override
  String get restConfirm => 'Descansar';

  @override
  String get restLongDone => 'Descanso largo realizado.';

  @override
  String get restRequestShortSent =>
      'Petición de descanso corto enviada al DM.';

  @override
  String get restRequestLongTitle => 'Pedir descanso largo';

  @override
  String restRequestLongMessage(String amount) {
    String _temp0 = intl.Intl.selectLogic(amount, {
      'all': 'El DM recibirá la petición. Al aprobarla se recuperarán los puntos de golpe, los espacios de conjuro, los recursos de descanso largo y todos los dados de golpe.',
      'other': 'El DM recibirá la petición. Al aprobarla se recuperarán los puntos de golpe, los espacios de conjuro, los recursos de descanso largo y la mitad de los dados de golpe.',
    });
    return '$_temp0';
  }

  @override
  String get restRequestConfirm => 'Pedir';

  @override
  String get restRequestLongSent => 'Petición de descanso largo enviada al DM.';

  @override
  String get restRequestCancelled => 'Petición de descanso cancelada.';

  @override
  String get restApproved => 'Descanso aprobado';

  @override
  String get restNoLongerPending =>
      'La petición de descanso ya no está pendiente.';

  @override
  String get restTitle => 'Descansos';

  @override
  String get restShort => 'Descanso corto';

  @override
  String get restLong => 'Descanso largo';

  @override
  String get restRequestShort => 'Pedir descanso corto';

  @override
  String get restRequestLong => 'Pedir descanso largo';

  @override
  String restWaitingForDm(String description) {
    return 'Esperando al DM · $description';
  }

  @override
  String get restCancel => 'Cancelar';

  @override
  String get restNoHitDice => 'Este personaje no tiene dados de golpe.';

  @override
  String restHitDiceLine(String className, int die, int remaining, int total) {
    return '$className (d$die)\nQuedan $remaining de $total';
  }

  @override
  String get restLess => 'Menos';

  @override
  String get restMore => 'Más';

  @override
  String get restRequestSheetPrompt =>
      '¿Cuántos dados de golpe quieres gastar para recuperar puntos de golpe?';

  @override
  String get restRequestNoHitDice =>
      'Sin dados de golpe: solo se recargarán los recursos de descanso corto.';

  @override
  String restRequestHealing(String healing) {
    return 'Curación esperada: $healing';
  }

  @override
  String get restRequestAfterApproval =>
      'El descanso se aplica cuando el DM lo apruebe.';

  @override
  String get restRequestSheetConfirm => 'Pedir descanso';

  @override
  String get restDialogPrompt =>
      '¿Cuántos dados de golpe se gastan para recuperar puntos de golpe?';

  @override
  String get combatSectionActions => 'Acciones';

  @override
  String get combatSectionSpells => 'Conjuros';

  @override
  String get combatSectionResources => 'Recursos';

  @override
  String get combatSectionStatus => 'Estado';

  @override
  String get combatSectionMore => 'Más';

  @override
  String get combatViewConditions => 'Estados';

  @override
  String get resourcesNoPactSlots => 'No quedan espacios de pacto.';

  @override
  String resourcesNoSlotsLevel(int level) {
    return 'No quedan espacios de nivel $level.';
  }

  @override
  String resourcesSlotsAvailable(String label, int available, int max) {
    return '$label: $available de $max disponibles';
  }

  @override
  String get resourcesSlotsTitle => 'Espacios de conjuro';

  @override
  String resourcesSlotLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String resourcesPactLevel(int level) {
    return 'Pacto (niv. $level)';
  }

  @override
  String get resourcesPact => 'Pacto';

  @override
  String get resourcesPactRecovery =>
      'Se recuperan con un descanso corto o largo.';

  @override
  String get resourcesSlotsHintDesktop =>
      'Clic para gastar un espacio; clic derecho para recuperarlo.';

  @override
  String get resourcesSlotsHintTouch =>
      'Toca para gastar un espacio; mantén pulsado para recuperarlo.';

  @override
  String get resourcesInitiativeDone =>
      'Recursos recuperados al tirar iniciativa.';

  @override
  String get resourcesInitiative => 'Recuperar al tirar iniciativa';

  @override
  String get resourcesTitle => 'Recursos';

  @override
  String get resourcesBetweenTurns => 'Entre turnos';

  @override
  String get resourceTimingOutOfTurn =>
      'Se gasta al final del turno de otra criatura';

  @override
  String get resourceTimingReaction => 'Reacción';

  @override
  String get resourceAllowsOwnAction => 'Acción propia';

  @override
  String get resourceAllowsAllyAction => 'Acción de un aliado';

  @override
  String get resourcesNoDescription => 'Sin descripción.';

  @override
  String resourcesNoUses(String name) {
    return 'No quedan usos de $name.';
  }

  @override
  String resourcesRechargeTitle(String name) {
    return 'Recarga de $name';
  }

  @override
  String resourcesRechargeLabel(String dice, int min) {
    return 'Resultado del $dice (se recupera con $min o más)';
  }

  @override
  String resourcesRecharged(String name) {
    return '$name se recupera.';
  }

  @override
  String resourcesNotRecharged(String name) {
    return '$name no se recupera esta vez.';
  }

  @override
  String get resourcesPointsLeft => 'Puntos restantes';

  @override
  String get resourcesViewOrigin => 'Ver origen';

  @override
  String resourcesAvailable(String name, int available, int max) {
    return '$name: $available de $max';
  }

  @override
  String get resourcesSpendOne => 'Gastar 1';

  @override
  String get resourcesRestoreOne => 'Recuperar 1';

  @override
  String get resourcesUse => 'Usar';

  @override
  String resourcesMaximum(int max) {
    return 'Máximo $max';
  }

  @override
  String get resourcesRollsPending => 'Tiradas pendientes de anotar';

  @override
  String resourcesRolls(String rolls) {
    return 'Tiradas: $rolls';
  }

  @override
  String resourcesRollDie(String dice) {
    return 'Tirar $dice';
  }

  @override
  String get resourcesSpend => 'Gastar';

  @override
  String get resourcesSpentFromPanel => 'Se gasta desde el panel de clase';

  @override
  String resourcesSpendTitle(String name) {
    return 'Gastar $name';
  }

  @override
  String resourcesSpendAmount(int max) {
    return 'Puntos a gastar (de 1 a $max)';
  }

  @override
  String get resourcesSpendHit => 'Impacta';

  @override
  String get resourcesSpendMiss => 'Falla';

  @override
  String get resourcesSpendCancel => 'Cancelar';

  @override
  String resourcesMissKept(String name) {
    return 'Fallo: $name conserva sus puntos.';
  }

  @override
  String get resourcesRegainHalf => 'recupera la mitad';

  @override
  String resourcesRegainAmount(String amount) {
    return 'recupera $amount';
  }

  @override
  String resourcesRechargeRoll(String roll) {
    return 'Tirar recarga ($roll)';
  }

  @override
  String get resourcesItemGone => 'El objeto ya no está en el inventario.';

  @override
  String resourcesUsed(String name) {
    return 'Usado: $name.';
  }

  @override
  String get resourcesConsumables => 'Consumibles rápidos';

  @override
  String resourcesQuantity(int quantity) {
    return 'Cantidad: $quantity';
  }

  @override
  String resourcesQuantityCharges(int quantity, int charges) {
    return 'Cantidad: $quantity · Cargas: $charges';
  }

  @override
  String get spellsTitle => 'Conjuros';

  @override
  String get spellsShow => 'Mostrar';

  @override
  String get spellsPrepare => 'Preparar conjuros';

  @override
  String get spellsCantrips => 'Trucos';

  @override
  String spellsLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get spellsLoading => 'Cargando conjuros…';

  @override
  String spellsAttackLabel(String name) {
    return 'Ataque: $name';
  }

  @override
  String spellsDamageLabel(String mode, String name, int level) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'critical': 'Daño: $name (crítico)',
      'both': 'Daño: $name (nivel $level) (crítico)',
      'level': 'Daño: $name (nivel $level)',
      'other': 'Daño: $name',
    });
    return '$_temp0';
  }

  @override
  String spellsHealLabel(String mode, String name, int level) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'level': 'Curación: $name (nivel $level)',
      'other': 'Curación: $name',
    });
    return '$_temp0';
  }

  @override
  String get spellsCostCantrip => 'Truco';

  @override
  String get spellsCostAtWill => 'A voluntad';

  @override
  String spellsCostUse(int count, String recharge) {
    return '$count/$recharge';
  }

  @override
  String get spellsCostRitual => 'Ritual';

  @override
  String spellsCostHitPoints(int cost) {
    return '$cost PG';
  }

  @override
  String spellsCostSlot(int level) {
    return 'Espacio de nivel $level';
  }

  @override
  String spellsNoSlots(int level) {
    return 'No quedan espacios de nivel $level.';
  }

  @override
  String spellsCastUse(String name, int left) {
    return 'Uso de $name gastado (quedan $left)';
  }

  @override
  String spellsCastHitPoints(String name, int level, int lost) {
    return '$name lanzado a nivel $level: pierdes $lost PG';
  }

  @override
  String spellsCastRitual(String name) {
    return '$name lanzado como ritual (10 minutos más)';
  }

  @override
  String spellsCastAtWill(String name) {
    return '$name lanzado a voluntad';
  }

  @override
  String spellsCastCantrip(String name) {
    return '$name lanzado';
  }

  @override
  String spellsCastSlot(int level) {
    return 'Espacio de nivel $level gastado';
  }

  @override
  String spellsCastSlotNamed(int level, String name) {
    return 'Espacio de nivel $level gastado: $name';
  }

  @override
  String spellsCastConcentrating(String message, String name) {
    return '$message. Concentrándote en $name.';
  }

  @override
  String spellsCastDone(String message) {
    return '$message.';
  }

  @override
  String spellsConcentrating(String name) {
    return 'Concentrándote en $name.';
  }

  @override
  String get spellsAttackRanged => 'Ataque a distancia';

  @override
  String get spellsAttackMelee => 'Ataque cuerpo a cuerpo';

  @override
  String get spellsAttack => 'Ataque';

  @override
  String spellsAttackSpell(String name) {
    return 'Ataque de conjuro: $name';
  }

  @override
  String spellsSaveOf(String ability) {
    return 'Salvación de $ability';
  }

  @override
  String get spellsSave => 'Salvación';

  @override
  String spellsSaveDcTitle(String name) {
    return 'CD de salvación: $name';
  }

  @override
  String spellsSaveDcAbility(int dc, String ability) {
    return 'CD $dc ($ability)';
  }

  @override
  String spellsSaveDc(int dc) {
    return 'CD $dc';
  }

  @override
  String get spellsDamage => 'Daño';

  @override
  String spellsDamageTitle(String name) {
    return 'Daño: $name';
  }

  @override
  String spellsTableCharacterLevel(int level, String dice) {
    return 'Tabla del conjuro a nivel de personaje $level: $dice';
  }

  @override
  String spellsTableLevel(int level, String dice) {
    return 'Tabla del conjuro a nivel $level: $dice';
  }

  @override
  String spellsCriticalDoubled(String damage) {
    return 'Crítico: dados doblados ($damage)';
  }

  @override
  String get spellsNoAbilityModifier => 'Sin modificador de característica';

  @override
  String get spellsHeal => 'Cura';

  @override
  String spellsHealTitle(String name) {
    return 'Curación: $name';
  }

  @override
  String get spellsAbilityModifier => 'Modificador de característica';

  @override
  String spellsAbilityModifierOf(String ability) {
    return 'Modificador de $ability';
  }

  @override
  String get spellsConcentrated => 'Concentrado';

  @override
  String get spellsConcentrate => 'Concentrarse';

  @override
  String spellsNoUsesUntil(String recharge) {
    return 'Sin usos hasta el $recharge';
  }

  @override
  String get spellsCastAsRitual => 'Lanzar como ritual';

  @override
  String get spellsCast => 'Lanzar';

  @override
  String get spellsNotPrepared => 'No preparado';

  @override
  String get spellsConcentration => 'Concentración';

  @override
  String get spellsRitual => 'Ritual';

  @override
  String spellsHitPointCost(int level, int cost) {
    return 'Sin espacios: lanzarlo a nivel $level cuesta $cost PG.';
  }

  @override
  String get spellsCastAtLevel => 'Lanzar a nivel';

  @override
  String get spellsRollAttack => 'Tirar ataque';

  @override
  String get spellsCritical => 'Crítico';

  @override
  String get spellsRollDamage => 'Tirar daño';

  @override
  String get spellsRollHeal => 'Tirar curación';

  @override
  String get spellsAsRitual => 'Como ritual';

  @override
  String get vitalsNoChanges => 'No hay cambios que guardar.';

  @override
  String get vitalsSentToDm => 'Enviado al DM para aprobación';

  @override
  String get vitalsMaxReset => 'PG máximos: vuelven al cálculo.';

  @override
  String get vitalsMaxUpdated => 'PG máximos actualizados.';

  @override
  String get vitalsAmountInvalid => 'Escribe una cantidad mayor que 0.';

  @override
  String get vitalsTemporary => 'PG temporales';

  @override
  String get vitalsHpShort => 'PG';

  @override
  String vitalsHpSemantics(int current, int max) {
    return '$current de $max puntos de golpe';
  }

  @override
  String get vitalsAddTemporary => 'Añadir PG temporales';

  @override
  String vitalsTempShort(int amount) {
    return '+$amount temp';
  }

  @override
  String vitalsTemporaryValue(int amount) {
    return 'PG temporales: $amount';
  }

  @override
  String get vitalsTempAdd => '+ temp';

  @override
  String get vitalsDamage => 'Daño';

  @override
  String get vitalsAmount => 'Cantidad';

  @override
  String get vitalsHeal => 'Curar';

  @override
  String get vitalsBarLabel => 'Barra de PG';

  @override
  String vitalsBarValue(int current, int max) {
    return '$current de $max';
  }

  @override
  String get vitalsMaxRange => 'Introduce un número entre 1 y 999.';

  @override
  String get vitalsMaxTitle => 'PG máximos';

  @override
  String get vitalsMaxOverridden =>
      'Valor fijado a mano. \"Volver al cálculo\" usa el de clase y nivel.';

  @override
  String get vitalsMaxManual => 'Fija un valor a mano en lugar del calculado.';

  @override
  String get vitalsCancel => 'Cancelar';

  @override
  String get vitalsMaxResetButton => 'Volver al cálculo';

  @override
  String get vitalsSave => 'Guardar';

  @override
  String get vitalsDeathSuccesses => 'Éxitos';

  @override
  String get vitalsDeathFailures => 'Fallos';

  @override
  String get vitalsDeathRoll => 'Tirar';

  @override
  String get vitalsDeathSaveLabel => 'Salvación de muerte';

  @override
  String get vitalsDeathNote => 'Anota tu salvación contra muerte';

  @override
  String get vitalsDead => 'Ha muerto';

  @override
  String get vitalsDeadNote =>
      'La curación no basta: solo el DM puede devolver a la vida a este personaje.';

  @override
  String get vitalsRevive => 'Devolver a la vida';

  @override
  String vitalsRevived(String name) {
    return '$name vuelve a la vida.';
  }

  @override
  String vitalsDeathFailuresToDie(int count, String source) {
    return 'Mueres con $count fallos ($source).';
  }

  @override
  String get vitalsNoStates => 'Sin estados';

  @override
  String get vitalsState => 'Estado';

  @override
  String vitalsConditionAdded(String title) {
    return '$title añadido';
  }

  @override
  String get vitalsExhaustionTitle => 'Nivel de agotamiento';

  @override
  String vitalsExhaustionCurrent(int level) {
    return 'Nivel $level (actual)';
  }

  @override
  String vitalsExhaustionOption(int level) {
    return 'Nivel $level';
  }

  @override
  String vitalsExhaustionSet(String title, int level) {
    return '$title: nivel $level';
  }

  @override
  String vitalsConditionRemoved(String title) {
    return '$title quitado';
  }

  @override
  String get vitalsRemove => 'Quitar';

  @override
  String get vitalsConcentrationLost => 'Concentración perdida';

  @override
  String get vitalsCondition => 'Condición';

  @override
  String get vitalsAdd => 'Añadir';

  @override
  String get vitalsAddCondition => 'Añadir condición';

  @override
  String get conditionPickerLoadFailed =>
      'No se pudo cargar la lista de condiciones.';

  @override
  String get conditionPickerRetry => 'Reintentar';

  @override
  String get conditionPickerNone => 'No hay más condiciones disponibles.';

  @override
  String get conditionPickerDescription => 'Ver descripción';

  @override
  String get conditionPickerTitle => 'Añadir condición';

  @override
  String get conditionPickerCancel => 'Cancelar';

  @override
  String get skillRollsNormal => 'Normal';

  @override
  String get skillRollsAdvantage => 'Con ventaja';

  @override
  String get skillRollsDisadvantage => 'Con desventaja';

  @override
  String pointBuyRemaining(int remaining, int budget) {
    return 'Puntos restantes: $remaining / $budget';
  }

  @override
  String get pointBuySubtract => 'Restar';

  @override
  String get pointBuyAdd => 'Sumar';

  @override
  String get pointBuyCancel => 'Cancelar';

  @override
  String get pointBuyApply => 'Aplicar';

  @override
  String get restRollsTitle => 'Tira tus dados';

  @override
  String get restRollsHeading => 'Tiradas del descanso';

  @override
  String get restRollsSubtitle =>
      'Tira los dados en la mesa y escribe cada resultado, o usa el dado virtual.';

  @override
  String get restRollsNone => 'No hay tiradas pendientes.';

  @override
  String restRollsInstruction(int count, String dice) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tira $count $dice.',
      one: 'Tira 1 $dice.',
    );
    return '$_temp0';
  }

  @override
  String restRollsFieldLabel(int index, int sides) {
    return 'Tirada $index (1 a $sides)';
  }

  @override
  String restRollsFieldError(int sides) {
    return 'Escribe un número de 1 a $sides';
  }

  @override
  String restRollsDiceLabel(String name, int index) {
    return '$name: tirada $index';
  }

  @override
  String get restRollsSave => 'Guardar tiradas';

  @override
  String get retrainingTitle => 'Cambiar mejoras y dotes';

  @override
  String get retrainingRetry => 'Reintentar';

  @override
  String get retrainingEmpty =>
      'Todavía no elegiste ninguna mejora de característica ni dote al subir de nivel.';

  @override
  String retrainingCurrentFeat(String name) {
    return 'Dote: $name';
  }

  @override
  String retrainingCurrentFeatAbility(String name, String ability) {
    return 'Dote: $name (+1 $ability)';
  }

  @override
  String retrainingCurrentAsi(int amount, String ability) {
    return '+$amount $ability';
  }

  @override
  String retrainingLevelHeading(int level, String className) {
    return 'Nivel $level de $className';
  }

  @override
  String get retrainingCancel => 'Cancelar';

  @override
  String get retrainingChange => 'Cambiar';

  @override
  String get retrainingKindAbility => 'Mejora de característica';

  @override
  String get retrainingKindFeat => 'Dote';

  @override
  String retrainingSpread(int points, int left) {
    return 'Reparte $points puntos (quedan $left).';
  }

  @override
  String retrainingFeatRaises(String name, int amount) {
    return '$name sube +$amount a:';
  }

  @override
  String get retrainingSave => 'Guardar cambio';

  @override
  String get retrainingRemovePoint => 'Quitar un punto';

  @override
  String get retrainingAddPoint => 'Sumar un punto';

  @override
  String get retrainingSentToDm => 'Enviado al DM para aprobación';

  @override
  String get retrainingSaved => 'Cambio guardado.';

  @override
  String get invalidChoicesTitle => 'Sustituye lo que ya no cumples';

  @override
  String get invalidChoicesRetry => 'Reintentar';

  @override
  String invalidChoicesIntro(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'packAll': 'El DM ha desactivado el paquete de contenido de lo siguiente. Elige otra opción para cada uno.',
      'packSome': 'Ya no cumples los requisitos de lo siguiente o pertenece a un paquete desactivado en la campaña. Elige otra opción para cada uno.',
      'content': 'Una versión nueva de un paquete de contenido quitó o cambió parte de lo siguiente. Elige otra opción para cada uno.',
      'linked': 'Cambió una elección de la que dependen otras. Vuelve a elegir las que ya no encajan bajo la nueva respuesta.',
      'other': 'Tus características han cambiado y ya no cumples los requisitos de lo siguiente. Elige otra opción para cada uno.',
    });
    return '$_temp0';
  }

  @override
  String get invalidChoicesConfirm => 'Sustituir';

  @override
  String get invalidChoicesNoValid =>
      'No hay ninguna opción válida: se quitará sin sustituirla.';

  @override
  String invalidChoicesFeatRaises(String name, int amount) {
    return '$name sube +$amount a:';
  }

  @override
  String get proficienciesArmor => 'Armaduras';

  @override
  String get proficienciesWeapons => 'Armas';

  @override
  String get proficienciesTools => 'Herramientas';

  @override
  String get proficienciesLanguages => 'Idiomas';

  @override
  String get proficienciesSourceManual => 'añadida a mano';

  @override
  String get proficienciesExpertise => 'Pericia';

  @override
  String get proficienciesProficient => 'Competente';

  @override
  String proficienciesOrigin(String origin) {
    return 'Origen: $origin';
  }

  @override
  String get proficienciesInInventory => 'En el inventario';

  @override
  String get proficienciesNotCarried => 'No la tienes';

  @override
  String get proficienciesViewDescription => 'Ver descripción';

  @override
  String get proficienciesKindTool => 'Herramienta';

  @override
  String get proficienciesKindLanguage => 'Idioma';

  @override
  String get spellPickerTitle => 'Añadir hechizos';

  @override
  String get spellPickerDone => 'Listo';

  @override
  String spellPickerAdd(int count) {
    return 'Añadir ($count)';
  }

  @override
  String spellPickerAddLimited(int count, int limit) {
    return 'Añadir ($count/$limit)';
  }

  @override
  String spellPickerLimit(int limit) {
    return 'Como máximo $limit más.';
  }

  @override
  String get spellPickerClass => 'Clase';

  @override
  String get spellPickerSearch => 'Buscar hechizo';

  @override
  String get spellPickerLevel => 'Nivel';

  @override
  String get spellPickerAllLevels => 'Todos los niveles';

  @override
  String get spellPickerRetry => 'Reintentar';

  @override
  String get spellPickerNoMatch => 'Ningún hechizo coincide con la búsqueda.';

  @override
  String get spellPickerConcentration => 'Concentración';

  @override
  String get prepareSpellsTitle => 'Prepara tus conjuros';

  @override
  String get prepareSpellsRetry => 'Reintentar';

  @override
  String get prepareSpellsNone => 'Este personaje no prepara conjuros.';

  @override
  String get prepareSpellsKeep => 'Mantener los de ayer';

  @override
  String get prepareSpellsConfirm => 'Preparar';

  @override
  String prepareSpellsCounter(int count, int max) {
    return '$count de $max';
  }

  @override
  String get prepareSpellsAlways => 'Siempre preparados';

  @override
  String get prepareSpellsSearch => 'Buscar conjuro';

  @override
  String get prepareSpellsNoMatch => 'Ningún conjuro coincide.';

  @override
  String get prepareSpellsConcentration => 'Concentración';

  @override
  String get prepareSpellsRitual => 'Ritual';

  @override
  String get originChoicesSourceSubrace => 'Subraza';

  @override
  String get originChoicesSourceBackground => 'Trasfondo';

  @override
  String get originChoicesSourceCampaign => 'Campaña';

  @override
  String get originChoicesSourceClass => 'Clase · nivel 1';

  @override
  String get originChoicesSourceRace => 'Raza';

  @override
  String originChoicesLanguage(int number) {
    return 'Idioma $number';
  }

  @override
  String originChoicesTool(int number) {
    return 'Herramienta $number';
  }

  @override
  String originChoicesValue(int number) {
    return 'Valor $number';
  }

  @override
  String originChoicesResistance(String type) {
    return 'Resistencia al daño $type.';
  }

  @override
  String originChoicesOptional(String source) {
    return '$source · opcional';
  }

  @override
  String originChoicesCount(int count, int choose) {
    return '$count de $choose';
  }

  @override
  String get originChoicesSearch => 'Buscar';

  @override
  String get originChoicesNoOptions => 'No hay opciones disponibles.';

  @override
  String get originChoicesNoMatch => 'Ninguna opción coincide.';

  @override
  String originChoicesFeatRaises(String name, int amount) {
    return '$name sube +$amount a:';
  }

  @override
  String originChoicesRemovedSaves(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Con $name pierdes la competencia en $count salvaciones:',
      one: 'Con $name pierdes la competencia en 1 salvación:',
    );
    return '$_temp0';
  }

  @override
  String originChoicesSkillsFewer(String name, int count) {
    return '$name: eliges $count habilidad(es) de clase menos';
  }

  @override
  String originChoicesSkillsMore(String name, int count) {
    return '$name: eliges $count habilidad(es) de clase más';
  }

  @override
  String get itemEnhancementsTitle => 'Mejoras de objetos';

  @override
  String itemEnhancementsLimit(String feature, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$feature: hasta $count mejoras por objeto.',
      one: '$feature: hasta 1 mejora por objeto.',
    );
    return '$_temp0';
  }

  @override
  String get itemEnhancementsEnhance => 'Mejorar objeto';

  @override
  String get itemEnhancementsGrafts => 'Injertos';

  @override
  String itemEnhancementsGraft(String name, String slot, String state) {
    String _temp0 = intl.Intl.selectLogic(state, {
      'equipped': '$name · $slot · equipado',
      'other': '$name · $slot',
    });
    return '$_temp0';
  }

  @override
  String get itemEnhancementsGraftRule => 'Solo un injerto equipado por zona.';

  @override
  String get itemEnhancementsNothing =>
      'No tienes armas, armaduras ni escudos que mejorar.';

  @override
  String get itemEnhancementsWhich => '¿Qué objeto mejoras?';

  @override
  String get itemEnhancementsSentToDm => 'Enviado al DM para aprobación';

  @override
  String itemEnhancementsSaved(String item) {
    return 'Mejoras de $item guardadas.';
  }

  @override
  String get itemEnhancementsAttack => 'Ataque';

  @override
  String get itemEnhancementsDamageLabel => 'Daño';

  @override
  String get itemEnhancementsArmorClass => 'CA';

  @override
  String get itemEnhancementsChange => 'Cambiar mejoras';

  @override
  String itemEnhancementsDamage(String value) {
    return 'Daño $value';
  }

  @override
  String itemEnhancementsProperties(String list) {
    return 'Propiedades: $list';
  }

  @override
  String itemEnhancementsBreakdownTitle(String label, String item) {
    return '$label de $item';
  }

  @override
  String itemEnhancementsRequires(String names) {
    return 'Requiere $names';
  }

  @override
  String itemEnhancementsDialogTitle(String item) {
    return 'Mejoras de $item';
  }

  @override
  String itemEnhancementsCount(int count, int max) {
    return '$count de $max';
  }

  @override
  String itemEnhancementsLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String get itemEnhancementsCancel => 'Cancelar';

  @override
  String get itemEnhancementsSave => 'Guardar';

  @override
  String get sheetOverrideTooltip => 'Valor modificado manualmente';

  @override
  String get sheetExpertise => 'Pericia';

  @override
  String get sheetProficient => 'Competente';

  @override
  String get sheetNotProficient => 'Sin competencia';

  @override
  String sheetDcValue(int dc) {
    return 'CD $dc';
  }

  @override
  String sheetAbilityCheck(String ability) {
    return 'Prueba de $ability';
  }

  @override
  String sheetSaveRoll(String ability) {
    return 'Salvación de $ability';
  }

  @override
  String get sheetSummaryAbilities => 'Características';

  @override
  String get sheetSummaryCombat => 'Combate';

  @override
  String get sheetSummaryArmorClass => 'CA';

  @override
  String get sheetSummaryInitiative => 'Iniciativa';

  @override
  String get sheetSummarySpeed => 'Velocidad';

  @override
  String get sheetSummaryMaxHp => 'PG máx';

  @override
  String get sheetSummaryPassivePerception => 'Percepción pasiva';

  @override
  String get sheetSummaryProficiency => 'Competencia';

  @override
  String get sheetSummaryCurrentHp => 'PG actuales';

  @override
  String get sheetSummaryTempHp => 'PG temporales';

  @override
  String get sheetSummaryInspiration => 'Inspiración';

  @override
  String get sheetSummaryYes => 'Sí';

  @override
  String get sheetSummaryNo => 'No';

  @override
  String get sheetSummaryHeightWeight => 'Altura y peso';

  @override
  String get sheetSummarySize => 'Tamaño';

  @override
  String get sheetSummaryClassDc => 'CD de clase';

  @override
  String get sheetSummaryCompanion => 'Compañero animal';

  @override
  String get sheetSummarySaves => 'Salvaciones';

  @override
  String get sheetSummaryItemEffects => 'Efectos de objetos';

  @override
  String get sheetDefensesTitle => 'Defensas';

  @override
  String get sheetDefensesResistances => 'Resistencias';

  @override
  String get sheetDefensesImmunities => 'Inmunidades';

  @override
  String get sheetDefensesConditions => 'Inmune a estados';

  @override
  String get sheetDefensesLostSaves => 'Sin competencia en salvación';

  @override
  String get sheetDefensesLostSkills => 'Sin competencia en habilidad';

  @override
  String get sheetInvalidNoticePack =>
      'Hay elecciones de un paquete desactivado';

  @override
  String get sheetInvalidNoticeRequirements =>
      'Hay elecciones que ya no cumplen sus requisitos';

  @override
  String get sheetInvalidNoticeContent =>
      'Hay elecciones cuyo contenido se quitó o cambió al actualizar un paquete';

  @override
  String get sheetInvalidNoticeReplace => 'Sustituir';

  @override
  String get sheetBreathTitle => 'Arma de aliento';

  @override
  String sheetBreathDamage(String dice, String type) {
    return '$dice de daño $type';
  }

  @override
  String sheetBreathSave(String ability) {
    return 'salvación de $ability';
  }

  @override
  String sheetBreathDcTitle(String name) {
    return 'CD de $name';
  }

  @override
  String get sheetSkillsTitle => 'Habilidades';

  @override
  String get sheetSkillsHint =>
      'Toca para tirar; mantén pulsado para ventaja o desventaja.';

  @override
  String get sheetSkillsPassives => 'Pasivas';

  @override
  String get sheetSkillsPerception => 'Percepción';

  @override
  String get sheetSkillsInvestigation => 'Investigación';

  @override
  String get sheetSkillsInsight => 'Perspicacia';

  @override
  String sheetSkillsPassiveTitle(String skill) {
    return '$skill pasiva';
  }

  @override
  String get sheetTraitsEmpty =>
      'Elige una raza y una clase en el editor para ver sus rasgos.';

  @override
  String get sheetTraitsRetry => 'Reintentar';

  @override
  String get sheetTraitsRacial => 'Rasgos raciales';

  @override
  String get sheetTraitsRacialNone => 'Sin rasgos raciales.';

  @override
  String get sheetFeatsTitle => 'Dotes';

  @override
  String get sheetFeatsNone => 'Sin dotes.';

  @override
  String get sheetFeatsOrigin => 'Raza o trasfondo';

  @override
  String sheetFeatsClassLevel(String className, int level) {
    return '$className · nivel $level';
  }

  @override
  String sheetFeatsLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String sheetFeatsAbility(String ability) {
    return '+1 $ability';
  }

  @override
  String sheetFeatsRequirement(String text) {
    return 'Requisito: $text';
  }

  @override
  String get sheetFeatsMissing => 'Esta dote ya no está en el catálogo.';

  @override
  String sheetFeaturesUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aún no disponibles',
      one: '1 aún no disponible',
    );
    return '$_temp0';
  }

  @override
  String sheetFeaturesClassTitle(String className, int level) {
    return 'Rasgos de $className (nivel $level)';
  }

  @override
  String get sheetFeaturesNone => 'Sin rasgos disponibles.';

  @override
  String sheetFeaturesLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String sheetFeaturesSubclassLevel(String subclass, int level) {
    return '$subclass · nivel $level';
  }

  @override
  String get sheetSpellsSpell => 'Conjuro';

  @override
  String sheetSpellsUses(int left, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$left de $max usos por descanso largo',
      one: '$left de 1 uso por descanso largo',
    );
    return '$_temp0';
  }

  @override
  String get sheetSpellsConcentration => 'Concentración';

  @override
  String get sheetSpellsSlots => 'Espacios de conjuro';

  @override
  String get sheetSpellsPact => 'Magia de pacto';

  @override
  String sheetSpellsSlotLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String sheetSpellsSlotUsed(int used, int max) {
    return 'Usados $used / $max';
  }

  @override
  String get sheetSpellsTitle => 'Hechizos';

  @override
  String get sheetSpellsNone => 'Este personaje no tiene hechizos.';

  @override
  String get sheetSpellsRace => 'Raza';

  @override
  String get sheetSpellsAlwaysPrepared => 'Siempre preparado';

  @override
  String get sheetSpellsPrepared => 'Preparado';

  @override
  String get sheetSpellsOther => 'Otros';

  @override
  String get sheetSpellcastingDc => 'CD';

  @override
  String get sheetSpellcastingAttack => 'Ataque';

  @override
  String get sheetSpellcastingCantripDc => 'CD de trucos';

  @override
  String get sheetSpellcastingCantripAttack => 'Ataque de trucos';

  @override
  String sheetSpellcastingDcTitle(String className) {
    return 'CD de conjuros ($className)';
  }

  @override
  String sheetSpellcastingAttackTitle(String className) {
    return 'Ataque de conjuros ($className)';
  }

  @override
  String sheetSpellcastingCantripDcTitle(String className) {
    return 'CD de trucos ($className)';
  }

  @override
  String sheetSpellcastingCantripAttackTitle(String className) {
    return 'Ataque de trucos ($className)';
  }

  @override
  String sheetSpellcastingCrit(int range) {
    return 'Crítico con $range-20';
  }

  @override
  String sheetSpellcastingSaveAutoFail(int value) {
    return 'Las salvaciones fallan con 1-$value';
  }

  @override
  String sheetSpellcastingPrepared(int count) {
    return 'Preparados máx. $count';
  }

  @override
  String sheetSpellcastingKnown(int count) {
    return 'Conocidos máx. $count';
  }

  @override
  String sheetSpellcastingCantrips(int count) {
    return 'Trucos máx. $count';
  }

  @override
  String get sheetEditorTitle => 'Editar hoja';

  @override
  String get sheetEditorSave => 'Guardar';

  @override
  String get sheetEditorApprovalNotice =>
      'Los cambios de un personaje activo se envían al DM para su aprobación.';

  @override
  String get sheetEditorIdentity => 'Identidad';

  @override
  String get sheetEditorName => 'Nombre';

  @override
  String get sheetEditorNameRequired => 'Introduce un nombre';

  @override
  String get sheetEditorHitPoints => 'Puntos de golpe';

  @override
  String get sheetEditorMoney => 'Dinero';

  @override
  String sheetEditorMoneyLabel(String coin) {
    return 'Dinero ($coin)';
  }

  @override
  String get sheetEditorMoneyInvalid => 'Introduce una cantidad válida';

  @override
  String get sheetEditorNotesSection => 'Notas e historia';

  @override
  String get sheetEditorNotes => 'Notas';

  @override
  String get sheetEditorBackstory => 'Historia del personaje';

  @override
  String get sheetEditorPersonality => 'Personalidad';

  @override
  String get sheetEditorTraits => 'Rasgos de personalidad';

  @override
  String get sheetEditorIdeal => 'Ideal';

  @override
  String get sheetEditorBond => 'Vínculo';

  @override
  String get sheetEditorFlaw => 'Defecto';

  @override
  String get sheetEditorBackgroundDetail => 'Detalle del trasfondo';

  @override
  String sheetEditorMaxChars(int max) {
    return 'Como máximo $max caracteres';
  }

  @override
  String get sheetEditorRace => 'Raza';

  @override
  String get sheetEditorSubrace => 'Subraza';

  @override
  String get sheetEditorRacialBonuses => 'Aplicar bonos raciales';

  @override
  String get sheetEditorBackground => 'Trasfondo';

  @override
  String get sheetEditorAlignment => 'Alineamiento';

  @override
  String get sheetEditorLoading => 'Cargando…';

  @override
  String get sheetEditorUnchosen => 'Sin elegir';

  @override
  String get sheetEditorBaseScores => 'Puntuaciones base';

  @override
  String get sheetEditorScoreRange => '1 a 30';

  @override
  String get sheetEditorClasses => 'Clases';

  @override
  String get sheetEditorAddClass => 'Añadir clase';

  @override
  String sheetEditorTotalLevel(int level) {
    return 'Nivel total: $level';
  }

  @override
  String get sheetEditorLevelHint =>
      'Subir el nivel desde aquí no pide los rasgos, dotes, hechizos ni puntos de golpe del nivel nuevo. Para eso, usa \"Subir de nivel\" en la hoja.';

  @override
  String get sheetEditorClass => 'Clase';

  @override
  String get sheetEditorLevel => 'Nivel';

  @override
  String get sheetEditorRemoveClass => 'Quitar clase';

  @override
  String get sheetEditorSubclass => 'Subclase';

  @override
  String get sheetEditorNoSubclass => 'Sin subclase';

  @override
  String get sheetEditorImprovements => 'Mejoras y dotes';

  @override
  String sheetEditorImprovementFeat(String name, String ability) {
    return '$name (+1 $ability)';
  }

  @override
  String sheetEditorImprovementAsi(int amount, String ability) {
    return '+$amount $ability';
  }

  @override
  String sheetEditorImprovementClass(String className, int level) {
    return '$className $level';
  }

  @override
  String sheetEditorImprovementLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String sheetEditorImprovementLine(String where, String summary) {
    return '$where: $summary';
  }

  @override
  String get sheetEditorRetrain => 'Cambiar mejoras y dotes';

  @override
  String get sheetEditorProficiencies => 'Competencias';

  @override
  String get sheetEditorSaves => 'Salvaciones';

  @override
  String get sheetEditorSkills => 'Habilidades';

  @override
  String get sheetEditorExpertise => 'Pericia';

  @override
  String get sheetEditorSpells => 'Hechizos';

  @override
  String get sheetEditorNoSpells => 'Sin hechizos.';

  @override
  String get sheetEditorAlways => 'Siempre';

  @override
  String get sheetEditorPrepared => 'Preparado';

  @override
  String get sheetEditorNotPrepared => 'No preparado';

  @override
  String get sheetEditorRemoveSpell => 'Quitar hechizo';

  @override
  String get sheetEditorFindSpells => 'Buscar hechizos';

  @override
  String get sheetEditorAddCasterFirst =>
      'Añade primero una clase que lance conjuros.';

  @override
  String get sheetEditorHpMaxAdd => 'Fijar los puntos de golpe máximos';

  @override
  String get sheetEditorHpMax => 'Puntos de golpe máximos';

  @override
  String sheetEditorHpNow(int hp) {
    return 'Ahora: $hp';
  }

  @override
  String get sheetEditorHpInvalid => 'Introduce un número mayor que 0';

  @override
  String get sheetEditorOverrides => 'Valores modificados';

  @override
  String get sheetEditorOverridesHint =>
      'Sustituyen al valor calculado de la hoja. La nota explica el motivo.';

  @override
  String get sheetEditorOverrideField => 'Campo';

  @override
  String get sheetEditorOverrideRemove => 'Quitar valor modificado';

  @override
  String get sheetEditorOverrideValue => 'Valor';

  @override
  String get sheetEditorOverrideAbilityHint =>
      '1 Fuerza · 2 Destreza · 3 Constitución · 4 Inteligencia · 5 Sabiduría · 6 Carisma';

  @override
  String get sheetEditorOverrideInt => 'Número entero';

  @override
  String get sheetEditorOverrideNote => 'Nota (opcional)';

  @override
  String get sheetEditorOverrideAdd => 'Añadir valor modificado';

  @override
  String get sheetEditorErrorClassMissing =>
      'Elige una clase en cada fila o quita la fila vacía.';

  @override
  String get sheetEditorErrorClassRepeated => 'No repitas la misma clase.';

  @override
  String get sheetEditorErrorLevel => 'El nivel total no puede superar 20.';

  @override
  String get sheetEditorErrorOverrideRepeated =>
      'No repitas el mismo valor modificado.';

  @override
  String get sheetEditorErrorManualHp =>
      'El modo manual de puntos de golpe requiere un valor modificado de \"Puntos de golpe máximos\".';

  @override
  String get sheetEditorNoChanges => 'No hay cambios que guardar.';

  @override
  String get sheetEditorSaved => 'Hoja guardada.';

  @override
  String get sheetEditorSentToDm => 'Enviado al DM para aprobación';

  @override
  String get dnd5eTabSummary => 'Resumen';

  @override
  String get dnd5eTabSkills => 'Habilidades';

  @override
  String get dnd5eTabTraits => 'Rasgos';

  @override
  String get dnd5eTabSpells => 'Hechizos';

  @override
  String get dnd5eCompendiumTabSpells => 'Hechizos';

  @override
  String get dnd5eCompendiumTabItems => 'Objetos';

  @override
  String get dnd5eCompendiumTabClasses => 'Clases';

  @override
  String get dnd5eCompendiumTabRaces => 'Razas';

  @override
  String get dnd5eCompendiumTabBeasts => 'Criaturas';

  @override
  String get dnd5eCompendiumTabConditions => 'Condiciones';

  @override
  String get dnd5eCompendiumTabRules => 'Reglas';

  @override
  String get dnd5eCompendiumTabTables => 'Tablas';

  @override
  String get dnd5eAttributionText =>
      'Contenido del System Reference Document 5.1, bajo licencia Creative Commons Attribution 4.0 International (CC-BY 4.0).';

  @override
  String get dnd5eAttributionLicenseTitle => 'Licencia CC-BY 4.0';

  @override
  String dnd5eLevelUpAction(int level) {
    return 'Subir a nivel $level';
  }

  @override
  String get dnd5eTableIdleTitle => 'Combate y mapa';

  @override
  String get dnd5eNoticeRest => 'El DM ha declarado un descanso';

  @override
  String get dnd5eItemFilterSimple => 'Sencillas';

  @override
  String get dnd5eItemFilterMartial => 'Marciales';

  @override
  String get dnd5eItemFilterLight => 'Ligeras';

  @override
  String get dnd5eItemFilterMedium => 'Intermedias';

  @override
  String get dnd5eItemFilterHeavy => 'Pesadas';

  @override
  String get dnd5eItemFilterStandardGear => 'Equipo común';

  @override
  String get dnd5eItemFilterPacks => 'Paquetes';

  @override
  String get dnd5eItemFilterKits => 'Útiles';

  @override
  String get dnd5eItemFilterArcaneFoci => 'Canalizadores arcanos';

  @override
  String get dnd5eItemFilterDruidicFoci => 'Canalizadores druídicos';

  @override
  String get dnd5eItemFilterHolySymbols => 'Símbolos sagrados';

  @override
  String get dnd5eItemFilterArtisan => 'De artesano';

  @override
  String get dnd5eItemFilterInstruments => 'Instrumentos';

  @override
  String get dnd5eItemFilterGames => 'Juegos';

  @override
  String get dnd5eItemFilterOtherTools => 'Otras';

  @override
  String get dnd5eItemFilterMounts => 'Monturas y animales';

  @override
  String get dnd5eItemFilterTack => 'Arreos y vehículos';

  @override
  String get dnd5eItemFilterWaterborne => 'Embarcaciones';

  @override
  String get dnd5eItemFilterPotions => 'Pociones';

  @override
  String get dnd5eItemFilterScrolls => 'Pergaminos';

  @override
  String get dnd5eItemFilterRings => 'Anillos';

  @override
  String get dnd5eItemFilterWands => 'Varitas';

  @override
  String get dnd5eItemFilterStaves => 'Bastones';

  @override
  String get dnd5eItemFilterRods => 'Varas';

  @override
  String get dnd5eItemFilterWondrous => 'Maravillosos';

  @override
  String get actionTypeAction => 'Acción';

  @override
  String get actionTypeBonusAction => 'Acción adicional';

  @override
  String get actionTypeReaction => 'Reacción';

  @override
  String get actionTypeOther => 'Otro';

  @override
  String actionTypeSemantics(String name) {
    return 'Tipo de acción: $name';
  }

  @override
  String actionTypeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutos',
      one: '$count minuto',
    );
    return '$_temp0';
  }

  @override
  String actionTypeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count horas',
      one: '$count hora',
    );
    return '$_temp0';
  }

  @override
  String get spellCategoryHealing => 'Curación';

  @override
  String get spellCategoryDamage => 'Daño';

  @override
  String get spellCategoryControl => 'Control';

  @override
  String get spellCategoryBuff => 'Apoyo';

  @override
  String get spellCategoryDefense => 'Defensa';

  @override
  String get spellCategoryUtility => 'Utilidad';

  @override
  String get spellCategorySummoning => 'Invocación';

  @override
  String characterActivityResourceLeft(int left, int max) {
    return 'Quedan $left de $max';
  }

  @override
  String get characterActivityCastRitual => 'Como ritual';

  @override
  String characterActivityCastSlot(int level) {
    return 'Conjuro con espacio de nivel $level';
  }

  @override
  String get characterActivityCast => 'Conjuro';

  @override
  String get combatMathNatural20 => '¡20 natural! Recuperas 1 PG.';

  @override
  String get combatMathNatural1Dead => '1 natural: dos fallos. Has muerto.';

  @override
  String get combatMathNatural1 => '1 natural: dos fallos.';

  @override
  String combatMathSuccessStable(int natural) {
    return 'Éxito ($natural): te estabilizas.';
  }

  @override
  String combatMathSuccess(int natural) {
    return 'Éxito ($natural).';
  }

  @override
  String combatMathFailureDead(int natural) {
    return 'Fallo ($natural). Has muerto.';
  }

  @override
  String combatMathFailure(int natural) {
    return 'Fallo ($natural).';
  }

  @override
  String get companionModelsSizeTiny => 'Diminuta';

  @override
  String get companionModelsSizeSmall => 'Pequeña';

  @override
  String get companionModelsSizeMedium => 'Mediana';

  @override
  String get companionModelsSizeLarge => 'Grande';

  @override
  String get companionModelsSizeHuge => 'Enorme';

  @override
  String get companionModelsSizeGargantuan => 'Gargantuesca';

  @override
  String companionModelsFilterRating(String rating) {
    return 'VD $rating o menos';
  }

  @override
  String companionModelsFilterSize(String sizes) {
    return 'tamaño $sizes';
  }

  @override
  String get companionModelsFilterOr => ' o ';

  @override
  String get characterFormatAbilityAbbrStr => 'Fue';

  @override
  String get characterFormatAbilityAbbrDex => 'Des';

  @override
  String get characterFormatAbilityAbbrCon => 'Con';

  @override
  String get characterFormatAbilityAbbrInt => 'Int';

  @override
  String get characterFormatAbilityAbbrWis => 'Sab';

  @override
  String get characterFormatAbilityAbbrCha => 'Car';

  @override
  String get characterFormatSkillAcrobatics => 'Acrobacias';

  @override
  String get characterFormatSkillAnimalHandling => 'Trato con animales';

  @override
  String get characterFormatSkillArcana => 'Arcanos';

  @override
  String get characterFormatSkillAthletics => 'Atletismo';

  @override
  String get characterFormatSkillDeception => 'Engaño';

  @override
  String get characterFormatSkillHistory => 'Historia';

  @override
  String get characterFormatSkillInsight => 'Perspicacia';

  @override
  String get characterFormatSkillIntimidation => 'Intimidación';

  @override
  String get characterFormatSkillInvestigation => 'Investigación';

  @override
  String get characterFormatSkillMedicine => 'Medicina';

  @override
  String get characterFormatSkillNature => 'Naturaleza';

  @override
  String get characterFormatSkillPerception => 'Percepción';

  @override
  String get characterFormatSkillPerformance => 'Interpretación';

  @override
  String get characterFormatSkillPersuasion => 'Persuasión';

  @override
  String get characterFormatSkillReligion => 'Religión';

  @override
  String get characterFormatSkillSleightOfHand => 'Juego de manos';

  @override
  String get characterFormatSkillStealth => 'Sigilo';

  @override
  String get characterFormatSkillSurvival => 'Supervivencia';

  @override
  String get characterFormatAlignmentLawfulGood => 'Legal bueno';

  @override
  String get characterFormatAlignmentNeutralGood => 'Neutral bueno';

  @override
  String get characterFormatAlignmentChaoticGood => 'Caótico bueno';

  @override
  String get characterFormatAlignmentLawfulNeutral => 'Legal neutral';

  @override
  String get characterFormatAlignmentNeutral => 'Neutral';

  @override
  String get characterFormatAlignmentChaoticNeutral => 'Caótico neutral';

  @override
  String get characterFormatAlignmentLawfulEvil => 'Legal malvado';

  @override
  String get characterFormatAlignmentNeutralEvil => 'Neutral malvado';

  @override
  String get characterFormatAlignmentChaoticEvil => 'Caótico malvado';

  @override
  String get characterFormatIdealLawful => 'Legal';

  @override
  String get characterFormatIdealChaotic => 'Caótico';

  @override
  String get characterFormatIdealGood => 'Bueno';

  @override
  String get characterFormatIdealEvil => 'Malvado';

  @override
  String get characterFormatIdealAny => 'Cualquiera';

  @override
  String get characterFormatOverrideHitPointsMax => 'Puntos de golpe máximos';

  @override
  String get characterFormatOverrideArmorClass => 'Clase de armadura';

  @override
  String get characterFormatOverrideSpeed => 'Velocidad';

  @override
  String get characterFormatOverrideInitiative => 'Iniciativa';

  @override
  String get characterFormatOverrideProficiencyBonus =>
      'Bonificador de competencia';

  @override
  String get characterFormatOverridePassivePerception => 'Percepción pasiva';

  @override
  String get characterFormatOverrideSpellSaveDc => 'CD de conjuros';

  @override
  String get characterFormatOverrideSpellAttackBonus => 'Ataque de conjuros';

  @override
  String characterFormatOverrideAbilityScore(String ability) {
    return 'Puntuación de $ability';
  }

  @override
  String characterFormatOverrideSave(String ability) {
    return 'Salvación de $ability';
  }

  @override
  String characterFormatOverrideSkill(String skill) {
    return 'Habilidad: $skill';
  }

  @override
  String characterFormatOverrideSpellcastingAbility(String className) {
    return 'Característica de conjuros ($className)';
  }

  @override
  String characterFormatRitualActive(String spell) {
    return 'Ritual activado: $spell';
  }

  @override
  String get characterFormatSpeedSwim => 'Nado';

  @override
  String get characterFormatSpeedClimb => 'Trepar';

  @override
  String get characterFormatSpeedFly => 'Vuelo';

  @override
  String get characterFormatProficiencyLightArmor => 'Armaduras ligeras';

  @override
  String get characterFormatProficiencyMediumArmor => 'Armaduras medias';

  @override
  String get characterFormatProficiencyHeavyArmor => 'Armaduras pesadas';

  @override
  String get characterFormatProficiencyAllArmor => 'Todas las armaduras';

  @override
  String get characterFormatProficiencyShields => 'Escudos';

  @override
  String get characterFormatProficiencyExoticArmor => 'Armaduras exóticas';

  @override
  String get characterFormatProficiencySimpleWeapons => 'Armas sencillas';

  @override
  String get characterFormatProficiencyMartialWeapons => 'Armas marciales';

  @override
  String get characterFormatProficiencyExoticWeapons => 'Armas exóticas';

  @override
  String get characterFormatProficiencySimpleFirearms =>
      'Armas de fuego sencillas';

  @override
  String get characterFormatProficiencyMartialFirearms =>
      'Armas de fuego marciales';

  @override
  String get characterFormatProficiencyExoticFirearms =>
      'Armas de fuego exóticas';

  @override
  String get characterFormatProficiencyBombs => 'Bombas';

  @override
  String get characterHeaderNoClass => 'Sin clase';

  @override
  String get characterHeaderNoRace => 'Sin raza';

  @override
  String characterHeaderLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String characterHeaderMissingTooltip(String missing) {
    return 'Falta en el catálogo: $missing. La ficha conserva los datos.';
  }

  @override
  String get characterHeaderMissingBadge => 'Contenido no disponible';

  @override
  String get characterHeaderBackground => 'Trasfondo';

  @override
  String get characterHeaderAlignment => 'Alineamiento';

  @override
  String get classThemeAdventurer => 'Aventurero';

  @override
  String get heightWeightRoll => 'Tirar';

  @override
  String heightWeightRaceTable(String table) {
    return 'Tabla de la raza: $table';
  }

  @override
  String get heightWeightNoTable =>
      'Esta raza no tiene tabla de altura y peso; escríbelos a mano.';

  @override
  String heightWeightTableRow(
    String height,
    String heightDice,
    int weight,
    String weightDice,
  ) {
    return 'base $height + $heightDice; $weight lb × $weightDice';
  }

  @override
  String heightWeightRollSummary(
    String heightDice,
    int heightRoll,
    String height,
    String weightDice,
    int weightRoll,
    int weight,
  ) {
    return 'Altura $heightDice = $heightRoll → $height · Peso $weightDice = $weightRoll → $weight lb';
  }

  @override
  String levelUpControllerEnterValues(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Escribe $count valores',
      one: 'Escribe 1 valor',
    );
    return '$_temp0';
  }

  @override
  String levelUpControllerChooseOptions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elige $count opciones',
      one: 'Elige 1 opción',
    );
    return '$_temp0';
  }

  @override
  String levelUpControllerNotEligible(String name, String reason) {
    return '$name: $reason';
  }

  @override
  String get levelUpControllerRequirementsFallback =>
      'no cumples los requisitos';

  @override
  String levelUpControllerDependsOnOther(String name) {
    return '$name: depende de otra elección de este nivel';
  }

  @override
  String get levelUpControllerTheirMaximum => 'su máximo';

  @override
  String levelUpControllerSpreadPoints(int points, String cap) {
    return 'Reparte $points puntos (ninguna puede pasar de $cap)';
  }

  @override
  String get levelUpControllerChooseFeat => 'Elige una dote';

  @override
  String levelUpControllerChooseAbility(String name) {
    return 'Elige la característica que sube $name';
  }

  @override
  String levelUpControllerCannotRaise(String name, String ability, int max) {
    return '$name no puede subir $ability por encima de $max';
  }

  @override
  String levelUpControllerChooseSaves(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elige las $count salvaciones que pierdes con $name',
      one: 'Elige la salvación que pierdes con $name',
    );
    return '$_temp0';
  }

  @override
  String get levelUpControllerLoadingPlan => 'Cargando el plan de subida…';

  @override
  String get levelUpControllerCannotLevelClass =>
      'No puedes subir de nivel en esta clase.';

  @override
  String levelUpControllerEnterDie(int die) {
    return 'Escribe el resultado del dado (1-$die)';
  }

  @override
  String get levelUpControllerNoGrantedLevel =>
      'No tienes ningún nivel concedido por el DM.';

  @override
  String get characterModelsHpModeAverage => 'Promedio';

  @override
  String get characterModelsHpModeManual => 'Manual';

  @override
  String get characterModelsProficiencyTypeSkill => 'Habilidad';

  @override
  String get characterModelsProficiencyTypeSavingThrow => 'Salvación';

  @override
  String get characterModelsProficiencyTypeArmor => 'Armadura';

  @override
  String get characterModelsProficiencyTypeWeapon => 'Arma';

  @override
  String get characterModelsProficiencyTypeTool => 'Herramienta';

  @override
  String get characterModelsProficiencyTypeLanguage => 'Idioma';

  @override
  String get characterModelsProficiencySourceClass => 'Clase';

  @override
  String get characterModelsProficiencySourceRace => 'Raza';

  @override
  String get characterModelsProficiencySourceBackground => 'Trasfondo';

  @override
  String get characterModelsProficiencySourceManual => 'Manual';

  @override
  String get characterModelsPreparationCreation => 'Primera preparación';

  @override
  String get characterModelsPreparationLongRest => 'Tras el descanso largo';

  @override
  String get characterModelsPreparationLevelUp => 'Nuevo nivel';

  @override
  String get characterModelsMissingClass => 'clase o subclase';

  @override
  String get characterModelsMissingRace => 'raza';

  @override
  String get characterModelsMissingSpells => 'conjuros';

  @override
  String get characterModelsMissingBackground => 'trasfondo';

  @override
  String get characterModelsMissingContent => 'contenido';

  @override
  String get characterModelsInvalidPackDisabled =>
      'Este contenido pertenece a un paquete desactivado en la campaña.';

  @override
  String get characterModelsInvalidRequirements =>
      'Ya no cumples sus requisitos.';

  @override
  String get characterModelsInvalidContentRemoved =>
      'Una versión nueva de su paquete de contenido lo quitó.';

  @override
  String get characterModelsInvalidContentChanged =>
      'Una versión nueva de su paquete de contenido lo cambió después de que lo eligieras.';

  @override
  String get payloadFormatName => 'Nombre';

  @override
  String get payloadFormatRace => 'Raza';

  @override
  String get payloadFormatSubrace => 'Subraza';

  @override
  String get payloadFormatBackground => 'Trasfondo';

  @override
  String get payloadFormatAlignment => 'Alineamiento';

  @override
  String get payloadFormatApplyRacialBonuses => 'Aplicar bonos raciales';

  @override
  String get payloadFormatHpMode => 'Modo de puntos de golpe';

  @override
  String get payloadFormatBaseAbilities => 'Puntuaciones base';

  @override
  String get payloadFormatClasses => 'Clases';

  @override
  String get payloadFormatProficiencies => 'Competencias';

  @override
  String get payloadFormatSpells => 'Hechizos';

  @override
  String get payloadFormatOverrides => 'Valores modificados';

  @override
  String get payloadFormatNotes => 'Notas';

  @override
  String get payloadFormatBackstory => 'Trasfondo (historia)';

  @override
  String get payloadFormatPersonalityTraits => 'Rasgos de personalidad';

  @override
  String get payloadFormatIdeals => 'Ideal';

  @override
  String get payloadFormatBonds => 'Vínculo';

  @override
  String get payloadFormatFlaws => 'Defecto';

  @override
  String get payloadFormatBackgroundDetail => 'Detalle del trasfondo';

  @override
  String get payloadFormatHeight => 'Altura (pulgadas)';

  @override
  String get payloadFormatWeight => 'Peso (libras)';

  @override
  String get payloadFormatMoney => 'Dinero';

  @override
  String get payloadFormatNoneFeminine => 'Ninguna';

  @override
  String get payloadFormatNoneMasculine => 'Ninguno';

  @override
  String get payloadFormatYes => 'Sí';

  @override
  String get payloadFormatNo => 'No';

  @override
  String payloadFormatExpertise(String name) {
    return '$name (pericia)';
  }

  @override
  String payloadFormatPrepared(String name) {
    return '$name (preparado)';
  }

  @override
  String get changeDetailsRetrain => 'Mejora o dote';

  @override
  String get changeDetailsBeast => 'Bestia';

  @override
  String get changeDetailsName => 'Nombre';

  @override
  String get changeDetailsItemFallback => 'objeto';

  @override
  String get changeDetailsItemName => 'Objeto';

  @override
  String get changeDetailsCatalogItem => 'Objeto del catálogo';

  @override
  String get changeDetailsCategory => 'Categoría';

  @override
  String get changeDetailsDamage => 'Daño';

  @override
  String get changeDetailsArmorClass => 'CA';

  @override
  String get changeDetailsProperties => 'Propiedades';

  @override
  String get changeDetailsAttackBonus => 'Bonificador de ataque';

  @override
  String get changeDetailsDamageBonus => 'Bonificador de daño';

  @override
  String get changeDetailsAttunement => 'Sintonización';

  @override
  String get changeDetailsRequiresAttunement => 'Requiere sintonización';

  @override
  String get changeDetailsWeight => 'Peso';

  @override
  String get changeDetailsCatalogPrice => 'Precio de catálogo';

  @override
  String get changeDetailsDescription => 'Descripción';

  @override
  String get changeDetailsEffects => 'Efectos';

  @override
  String changeDetailsEnhancements(String item) {
    return 'Mejoras de $item';
  }

  @override
  String get wizardControllerMethodManual => 'Manual';

  @override
  String wizardControllerHelpManual(int min, int max) {
    return 'Escribe cada puntuación, de $min a $max.';
  }

  @override
  String get wizardControllerKindTraits => 'Rasgos de personalidad';

  @override
  String get wizardControllerKindIdeal => 'Ideal';

  @override
  String get wizardControllerKindBond => 'Vínculo';

  @override
  String get wizardControllerKindFlaw => 'Defecto';

  @override
  String get wizardControllerOriginClass => 'Clase';

  @override
  String get wizardControllerOriginBackground => 'Trasfondo';

  @override
  String get wizardControllerOriginStepLabelBoth =>
      'Elecciones de origen y clase';

  @override
  String get wizardControllerOriginStepLabelClass => 'Elecciones de clase';

  @override
  String get wizardControllerOriginStepLabelRace =>
      'Elecciones de raza y trasfondo';

  @override
  String get wizardControllerOriginStepTitleBoth => 'Tu origen y tu clase';

  @override
  String get wizardControllerOriginStepTitleClass => 'Tu clase';

  @override
  String get wizardControllerOriginStepTitleRace => 'Tu origen';

  @override
  String get wizardControllerOriginStepSubtitleBoth =>
      'Tu raza, tu trasfondo y tu clase te piden decidir lo siguiente.';

  @override
  String get wizardControllerOriginStepSubtitleClass =>
      'Tu clase te pide decidir lo siguiente desde el nivel 1.';

  @override
  String get wizardControllerOriginStepSubtitleRace =>
      'Tu raza y tu trasfondo te piden decidir lo siguiente.';

  @override
  String wizardControllerChooseFeat(String name) {
    return '$name: elige una dote';
  }

  @override
  String wizardControllerChooseAbility(String name, String feat) {
    return '$name: elige la característica que sube $feat';
  }

  @override
  String wizardControllerMissingChoices(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name: faltan $count elecciones',
      one: '$name: falta 1 elección',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerChooseSaves(String name, int count, String feat) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name: elige las $count salvaciones que pierdes con $feat',
      one: '$name: elige la salvación que pierdes con $feat',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerStarterSkills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Con esta dote eliges $count habilidades de clase: ajústalas en Trasfondo',
      one: 'Con esta dote eliges 1 habilidad de clase: ajústalas en Trasfondo',
    );
    return '$_temp0';
  }

  @override
  String get wizardControllerLoadingChoices => 'Cargando las elecciones…';

  @override
  String wizardControllerTrinketRange(int min, int max) {
    return 'La tirada de baratija va de $min a $max';
  }

  @override
  String get wizardControllerMissingTraits => 'los rasgos';

  @override
  String get wizardControllerMissingOneTrait => 'un rasgo';

  @override
  String get wizardControllerMissingIdeal => 'el ideal';

  @override
  String get wizardControllerMissingBond => 'el vínculo';

  @override
  String get wizardControllerMissingFlaw => 'el defecto';

  @override
  String get wizardControllerMissingBackgroundDetail =>
      'el detalle del trasfondo';

  @override
  String get wizardControllerAnd => ' y ';

  @override
  String wizardControllerPersonalityIncomplete(String list) {
    return 'Personalidad incompleta: falta $list. Puedes completarla más tarde en la hoja.';
  }

  @override
  String get wizardControllerEnterGoldRoll =>
      'Escribe el resultado de la tirada de oro';

  @override
  String wizardControllerGoldRange(int min, int max) {
    return 'La tirada va de $min a $max';
  }

  @override
  String get wizardControllerCompleteEquipment =>
      'Completa todas las elecciones de equipo';

  @override
  String get wizardControllerEnterName => 'Introduce un nombre';

  @override
  String get wizardControllerNameTooLong =>
      'El nombre admite como máximo 100 caracteres';

  @override
  String get wizardControllerChooseRace => 'Elige una raza';

  @override
  String get wizardControllerLoadingRace => 'Cargando la raza…';

  @override
  String get wizardControllerChooseSubrace => 'Elige una subraza';

  @override
  String get wizardControllerChooseClass => 'Elige una clase';

  @override
  String get wizardControllerLoadingClass => 'Cargando la clase…';

  @override
  String get wizardControllerChooseSubclass => 'Elige una subclase';

  @override
  String wizardControllerChooseSkills(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elige $count habilidades',
      one: 'Elige 1 habilidad',
    );
    return '$_temp0';
  }

  @override
  String get wizardControllerNoLanguages =>
      'Tu raza y trasfondo no te dan idiomas adicionales';

  @override
  String wizardControllerMaxLanguages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Como máximo $count idiomas a elegir',
      one: 'Como máximo 1 idioma a elegir',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerKindTooLong(String kind, int max) {
    return '$kind: como máximo $max caracteres';
  }

  @override
  String wizardControllerDetailTooLong(int max) {
    return 'El detalle del trasfondo admite como máximo $max caracteres';
  }

  @override
  String wizardControllerMaxCantrips(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Como máximo $count trucos',
      one: 'Como máximo 1 truco',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerMaxSpells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Como máximo $count hechizos',
      one: 'Como máximo 1 hechizo',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerMaxPrepared(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prepara como máximo $count hechizos',
      one: 'Prepara como máximo 1 hechizo',
    );
    return '$_temp0';
  }

  @override
  String wizardControllerOverBudget(int budget) {
    return 'Te has pasado de $budget puntos';
  }

  @override
  String get wizardControllerAssignSix => 'Asigna las seis puntuaciones';

  @override
  String wizardControllerEnterSixRolls(int min, int max) {
    return 'Escribe las seis tiradas ($min a $max)';
  }

  @override
  String wizardControllerScoresRange(int min, int max) {
    return 'Las puntuaciones van de $min a $max';
  }

  @override
  String get wizardControllerRaceLoadFailed =>
      'No se pudo cargar la raza. Inténtalo de nuevo.';

  @override
  String get wizardControllerClassLoadFailed =>
      'No se pudo cargar la clase. Inténtalo de nuevo.';

  @override
  String get wizardControllerTrinketName => 'Baratija';

  @override
  String panelUses(int current, int max) {
    return '$current / $max usos';
  }

  @override
  String get panelPoolSelf => 'Usar en ti';

  @override
  String get panelPoolOther => 'Usar en otro';

  @override
  String panelRollDie(String die) {
    return 'Tirar $die';
  }

  @override
  String get panelActive => 'Activo';

  @override
  String diceNatural(int value) {
    return 'd20 natural: $value';
  }

  @override
  String get diceCritical => '¡Crítico!';

  @override
  String get diceFumble => '¡Pifia!';

  @override
  String get rollCritical => '¡crítico!';

  @override
  String get rollFumble => 'pifia';

  @override
  String get diceDeathSaveRevive => '¡Recuperas 1 PG!';

  @override
  String get diceDeathSaveDoubleFailure => 'Dos fallos';

  @override
  String get diceErrorAdvantageOnlyD20 =>
      'Ventaja y desventaja solo se aplican a un d20.';

  @override
  String get diceAdvantageNote =>
      'Ventaja y desventaja se aplican al primer 1d20 de la expresión.';

  @override
  String dmFeedHitPoints(int before, int after, int max, String delta) {
    return '$before → $after / $max PG ($delta)';
  }

  @override
  String get restKindShort => 'corto';

  @override
  String get restKindLong => 'largo';

  @override
  String get restDescriptionShort => 'descanso corto';

  @override
  String get restDescriptionLong => 'descanso largo';

  @override
  String restDescriptionShortDice(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dados',
      one: '1 dado',
    );
    return 'descanso corto ($_temp0)';
  }

  @override
  String get itemCategoryPluralWeapon => 'Armas';

  @override
  String get itemCategoryPluralArmor => 'Armaduras';

  @override
  String get itemCategoryPluralShield => 'Escudos';

  @override
  String get itemCategoryPluralAdventuringGear => 'Equipo de aventura';

  @override
  String get itemCategoryPluralTool => 'Herramientas';

  @override
  String get itemCategoryPluralMount => 'Monturas y vehículos';

  @override
  String get itemCategoryPluralConsumable => 'Consumibles';

  @override
  String get itemCategoryPluralMagicItem => 'Objetos mágicos';

  @override
  String get itemCategoryPluralOther => 'Otros';

  @override
  String get itemCategoryWeapon => 'Arma';

  @override
  String get itemCategoryArmor => 'Armadura';

  @override
  String get itemCategoryShield => 'Escudo';

  @override
  String get itemCategoryAdventuringGear => 'Equipo de aventura';

  @override
  String get itemCategoryTool => 'Herramienta';

  @override
  String get itemCategoryMount => 'Montura o vehículo';

  @override
  String get itemCategoryConsumable => 'Consumible';

  @override
  String get itemCategoryMagicItem => 'Objeto mágico';

  @override
  String get itemCategoryOther => 'Otro';

  @override
  String get shopPresetSmithy => 'Herrería';

  @override
  String get shopPresetArmory => 'Armería';

  @override
  String get shopPresetGeneralStore => 'Tienda general';

  @override
  String get shopPresetAlchemist => 'Alquimista';

  @override
  String get shopCatalogFilterSimpleWeapons => 'Armas sencillas';

  @override
  String get shopCatalogFilterMartialWeapons => 'Armas marciales';

  @override
  String get shopCatalogFilterArmor => 'Armaduras';

  @override
  String get shopCatalogFilterAdventuringGear => 'Equipo de aventurero';

  @override
  String get shopCatalogFilterTools => 'Herramientas';

  @override
  String get shopCatalogFilterMounts => 'Monturas y vehículos';

  @override
  String get shopCatalogFilterPotions => 'Pociones';

  @override
  String get appearancePreviewTitle => 'Personaje de ejemplo';

  @override
  String get appearancePreviewClass => 'Mago · nivel 5';

  @override
  String get appearancePreviewArmorShort => 'CA ';

  @override
  String get appearancePreviewArmorTitle => 'Clase de armadura';

  @override
  String get appearancePreviewBase => 'Base';

  @override
  String get appearancePreviewDexterity => 'Destreza';

  @override
  String get appearancePreviewRing => 'Anillo de protección';

  @override
  String get appearancePreviewHp => 'PG';

  @override
  String get appearancePreviewHealing => '+8 curación';

  @override
  String get appearancePreviewDamage => '−5 daño';

  @override
  String get appearancePreviewMagic => 'magia';

  @override
  String get appearancePreviewAction => 'Lanzar conjuro';

  @override
  String contentPackCountClasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count clases',
      one: '1 clase',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountSubclasses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subclases',
      one: '1 subclase',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountFeatures(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rasgos de clase',
      one: '1 rasgo de clase',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountSpells(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conjuros',
      one: '1 conjuro',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountRaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count razas',
      one: '1 raza',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountSubraces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subrazas',
      one: '1 subraza',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountRaceExtensions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count razas ampliadas',
      one: '1 raza ampliada',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountTraits(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rasgos raciales',
      one: '1 rasgo racial',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountBackgrounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trasfondos',
      one: '1 trasfondo',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountFeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dotes',
      one: '1 dote',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountConditions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count condiciones',
      one: '1 condición',
    );
    return '$_temp0';
  }

  @override
  String contentPackCountTrinkets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baratijas',
      one: '1 baratija',
    );
    return '$_temp0';
  }

  @override
  String inventoryAttuned(int count, int max) {
    return 'Sintonizados $count/$max';
  }

  @override
  String get inventoryAttunementRemoved => 'Sintonía eliminada.';

  @override
  String get inventoryChipAttuned => 'Sintonizado';

  @override
  String get inventoryMenuUnattune => 'Quitar sintonía';

  @override
  String get inventoryMenuAttune => 'Sintonizar';

  @override
  String get sellAttuned => 'No puedes vender un objeto sintonizado.';

  @override
  String get combatPanelError => 'No se pudo leer este panel de clase.';

  @override
  String get panelEnd => 'Terminar';

  @override
  String panelItemChallenge(String value) {
    return 'VD $value';
  }

  @override
  String panelItemSpellLevel(String value) {
    return 'Nivel $value';
  }

  @override
  String get panelSlotNone => 'No tienes espacios de conjuro disponibles.';

  @override
  String panelSlotLevelChip(int level, int available) {
    return 'Nivel $level ($available)';
  }

  @override
  String panelSlotDamage(String damage) {
    return 'Daño: $damage';
  }

  @override
  String get panelSlotCritical => 'Crítico';

  @override
  String get panelSlotCriticalHint => 'Se duplican los dados.';

  @override
  String panelSlotBonus(String dice) {
    return 'Daño adicional ($dice)';
  }

  @override
  String panelSlotConfirm(String damage) {
    return 'Gastar espacio y tirar $damage';
  }

  @override
  String get panelCancel => 'Cancelar';

  @override
  String get panelAmountLabel => 'Cantidad';

  @override
  String get panelConvertNone => 'Ningún espacio se puede convertir ahora.';

  @override
  String panelConvertSlotChip(int level, int points) {
    return 'Nivel $level → +$points';
  }

  @override
  String panelConvertPointsChip(int points, int level) {
    return '$points → nivel $level';
  }

  @override
  String get panelDieSpend => 'Gastar';

  @override
  String panelModifierDamage(String value) {
    return '$value al daño';
  }

  @override
  String panelModifierAttack(String value) {
    return '$value al ataque';
  }

  @override
  String get panelItemPrepared => 'Preparado';

  @override
  String get panelItemNotPrepared => 'No preparado';

  @override
  String panelPreparedCount(int count, int max) {
    return '$count de $max preparados';
  }

  @override
  String panelResultRoll(String outcome, int value) {
    String _temp0 = intl.Intl.selectLogic(outcome, {
      'success': 'Sacaste $value: éxito.',
      'other': 'Sacaste $value: fallo.',
    });
    return '$_temp0';
  }

  @override
  String panelResultHeal(String target, int value) {
    String _temp0 = intl.Intl.selectLogic(target, {
      'self': 'Recuperas $value puntos de golpe.',
      'other': 'Otra criatura recupera $value puntos de golpe.',
    });
    return '$_temp0';
  }

  @override
  String panelResultDie(String dice) {
    return 'Un uso gastado: $dice.';
  }

  @override
  String panelResultStateStarted(String name) {
    return '$name iniciado.';
  }

  @override
  String panelResultStateEnded(String name) {
    return '$name terminado.';
  }

  @override
  String panelResultConcentrating(String name) {
    return 'Concentración: $name.';
  }

  @override
  String panelRollTableMissing(String name) {
    return 'La tabla $name no está en el catálogo.';
  }

  @override
  String get appearanceBodyFontSample =>
      'Tira 1d20 + 5 para atacar: 17 contra CA 15.';

  @override
  String get levelUpCelebrationTitle => '¡Subes de nivel!';

  @override
  String get appearanceClassColorsSection => 'Clase';

  @override
  String get appearanceClassColors => 'Color de clase en la ficha';

  @override
  String get appearanceClassColorsHint => 'Franja e ícono';

  @override
  String get gameMasterName => 'Dungeon Master';

  @override
  String get gameMasterShort => 'DM';

  @override
  String get currencyNoun => 'oro';

  @override
  String get currencyCapitalized => 'Oro';

  @override
  String get notesTabPersonality => 'Personalidad';

  @override
  String get notesTabNoPersonality => 'Sin personalidad.';

  @override
  String get notesTabTraits => 'Rasgos de personalidad';

  @override
  String get notesTabIdeal => 'Ideal';

  @override
  String get notesTabBond => 'Vínculo';

  @override
  String get notesTabFlaw => 'Defecto';

  @override
  String get notesTabBackgroundDetail => 'Detalle del trasfondo';

  @override
  String levelUpChoiceReplacePolicy(
    String policy,
    String levels,
    String rest,
    int count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hasta $count',
      one: 'una',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hasta $count',
      one: 'una',
    );
    String _temp2 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hasta $count',
      one: 'una',
    );
    String _temp3 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hasta $count',
      one: 'una',
    );
    String _temp4 = intl.Intl.selectLogic(rest, {
      'short': 'descanso corto',
      'long': 'descanso largo',
      'other': 'descanso $rest',
    });
    String _temp5 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hasta $count',
      one: 'una',
    );
    String _temp6 = intl.Intl.selectLogic(policy, {
      'everyLevel': 'Puedes sustituir $_temp0 en cada nivel de esta clase.',
      'whenGainingNew':
          'Puedes sustituir $_temp1 en los niveles en que esta elección da nuevas.',
      'atLevels': 'Puedes sustituir $_temp2 en los niveles de clase $levels.',
      'onRest': 'Puedes sustituir $_temp3 tras cada $_temp4 que apruebe el DM.',
      'other': 'Puedes sustituir $_temp5.',
    });
    return '$_temp6';
  }

  @override
  String get restRequestReplacementsTitle => 'Sustituciones';

  @override
  String get restRequestReplacementsHint =>
      'Opcional: cambia una elección conocida de cada una por otra. Se aplica cuando el DM aprueba el descanso.';

  @override
  String get restRequestReplaceOld => 'Sustituir';

  @override
  String get restRequestReplaceNew => 'Por';

  @override
  String get restRequestReplaceKeep => 'Mantener todas';

  @override
  String restDescriptionReplacement(String replaced, String selected) {
    return '$replaced por $selected';
  }

  @override
  String restDescriptionWithReplacements(String rest, String replacements) {
    return '$rest; sustituye $replacements';
  }

  @override
  String get measuresHeightUnit => 'pulgadas';

  @override
  String get measuresWeightUnit => 'libras';

  @override
  String get heightWeightHeightLabel => 'Altura (pulgadas)';

  @override
  String get heightWeightHeightHelper => '1 pie = 12 pulgadas';

  @override
  String get heightWeightWeightLabel => 'Peso (libras)';

  @override
  String originChoicesFixed(String items) {
    return 'Concedido: $items';
  }

  @override
  String levelUpChoiceFixed(String items) {
    return 'Concedido: $items';
  }

  @override
  String get itemModeCostNone => 'Libre';

  @override
  String get itemModeCostObjectInteraction => 'Interacción con objeto';

  @override
  String get itemModeCostBonusAction => 'Acción adicional';

  @override
  String get itemModeCostAction => 'Acción';

  @override
  String get itemModeCostCustom => 'Especial';

  @override
  String get itemFactsMode => 'Modo';

  @override
  String get itemFactsModeSwitch => 'Cambio de modo';

  @override
  String itemFactsModeRequires(String text) {
    return 'Requiere $text';
  }

  @override
  String itemModeChip(String name) {
    return 'Modo: $name';
  }

  @override
  String attacksModePickerTitle(String name) {
    return 'Cambiar modo: $name';
  }

  @override
  String attacksModeSwitched(String mode) {
    return 'Cambiado a $mode';
  }

  @override
  String get attacksModeTooltip => 'Cambiar modo';

  @override
  String get characterModelsInvalidLinkedChanged =>
      'La elección de la que depende cambió y no está bajo la nueva respuesta.';

  @override
  String get sheetInvalidNoticeLinked =>
      'Hay elecciones cuya elección vinculada cambió';

  @override
  String get sheetContentNoticeTitle =>
      'Una actualización de un paquete de contenido cambió algo que usa este personaje';

  @override
  String get sheetContentNoticeGotIt => 'Entendido';

  @override
  String get sheetContentNoticeClass => 'Clase';

  @override
  String get sheetContentNoticeSubclass => 'Subclase';

  @override
  String get sheetContentNoticeRace => 'Raza';

  @override
  String get sheetContentNoticeSubrace => 'Subraza';

  @override
  String get sheetContentNoticeBackground => 'Trasfondo';

  @override
  String get sheetContentNoticeSpell => 'Conjuro';

  @override
  String get sheetContentNoticeCreature => 'Compañero o forma';

  @override
  String get sheetContentNoticeItem => 'Objeto';

  @override
  String get sheetContentNoticeFixSheet =>
      'El DM lo cambia en el editor de la hoja.';

  @override
  String get sheetContentNoticeFixSpell =>
      'Quítalo o reemplázalo en la lista de conjuros.';

  @override
  String get sheetContentNoticeFixCreature => 'Cambia el compañero o la forma.';

  @override
  String get sheetContentNoticeFixItem => 'Quítalo del inventario.';

  @override
  String linkedChoiceSame(String value, String source) {
    return '$value, tomado de «$source»';
  }

  @override
  String linkedChoiceSamePending(String source) {
    return 'Toma el valor elegido en «$source».';
  }

  @override
  String linkedChoiceWithin(String source) {
    return 'Solo las opciones bajo tu respuesta en «$source».';
  }

  @override
  String linkedChoiceWithinPending(String source) {
    return 'Elige primero «$source».';
  }

  @override
  String get triggerRollAgain => 'Tirar dados otra vez';

  @override
  String get triggerRollExtra => 'Tirar extra';

  @override
  String triggerRollAgainLabel(String name) {
    return '$name: dados de daño otra vez';
  }

  @override
  String triggerRollExtraLabel(String name) {
    return '$name: daño extra';
  }

  @override
  String triggerSource(String source) {
    return 'De $source';
  }

  @override
  String get entitySectionTitle => 'Vehículos y formas';

  @override
  String get entityKindVehicle => 'Vehículo';

  @override
  String get entityKindForm => 'Forma';

  @override
  String get entityStatusInactive => 'Inactivo';

  @override
  String get entityStatusLost => 'Perdido';

  @override
  String entitySpeed(String speed) {
    return 'Velocidad $speed';
  }

  @override
  String entityArmorClass(int value) {
    return 'CA $value';
  }

  @override
  String entityHitPoints(int current, int max) {
    return 'PG $current / $max';
  }

  @override
  String entityTemporary(int value) {
    return '+$value temp.';
  }

  @override
  String entitySharedDamage(String role, String fraction) {
    return '$role recibe $fraction del daño';
  }

  @override
  String get entityRolePilot => 'Piloto';

  @override
  String get entityRolePassenger => 'Pasajero';

  @override
  String get entityCover => 'Cobertura';

  @override
  String get entityCoverTooltip =>
      'Cobertura total: no es un objetivo válido desde fuera';

  @override
  String get entityAmount => 'Cantidad';

  @override
  String get entityAmountInvalid => 'Escribe una cantidad positiva.';

  @override
  String get entityDamage => 'Daño';

  @override
  String get entityRepair => 'Reparar';

  @override
  String get entityHeal => 'Curar';

  @override
  String get entityQuickRepair => 'Reparación rápida';

  @override
  String get entityQuickRepairDone => 'Reparación rápida hecha.';

  @override
  String get entityMenuTooltip => 'Opciones del vehículo';

  @override
  String get entityMenuLost => 'Marcar como perdido';

  @override
  String entityMenuReplace(String cost) {
    return 'Reemplazar ($cost)';
  }

  @override
  String entityLostTitle(String name) {
    return '¿Marcar $name como perdido?';
  }

  @override
  String get entityLostBody =>
      'Todos los que están dentro salen. Puedes reemplazarlo más tarde.';

  @override
  String get entityCancel => 'Cancelar';

  @override
  String entityMarkedLost(String name) {
    return '$name se ha perdido.';
  }

  @override
  String entityReplaced(String name) {
    return '$name reemplazado.';
  }

  @override
  String get entityGrantVehicle => 'Vehículo concedido, aún sin construir.';

  @override
  String get entityGrantForm => 'Forma concedida, lista para adoptar.';

  @override
  String get entityGrantBuild => 'Construir';

  @override
  String get entityGrantTakeForm => 'Adoptar forma';

  @override
  String entityBuilt(String name) {
    return '$name construido.';
  }

  @override
  String entityFormTaken(String name) {
    return 'Adoptas la forma de $name.';
  }

  @override
  String get entityFormLeave => 'Dejar la forma';

  @override
  String get entitySeatsTitle => 'Asientos';

  @override
  String entitySeatEnterCost(String cost) {
    return 'entrar: $cost';
  }

  @override
  String entitySeatExitCost(String cost) {
    return 'salir: $cost';
  }

  @override
  String entitySeatFromLevel(int level) {
    return 'desde nivel $level';
  }

  @override
  String entitySeatFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count asientos libres',
      one: '1 asiento libre',
    );
    return '$_temp0';
  }

  @override
  String get entitySeatEnter => 'Entrar';

  @override
  String get entitySeatLeave => 'Salir';

  @override
  String get entitySeatUnseat => 'Sacar';

  @override
  String get entitySeatOther => 'Sentar a un personaje';

  @override
  String get entitySeatPickTitle => '¿Quién se sienta aquí?';

  @override
  String get entityOpenSeatsButton => 'Subir a un vehículo';

  @override
  String get entityOpenSeatsTitle => 'Asientos libres';

  @override
  String get entityOpenSeatsNone => 'Ningún vehículo tiene asientos libres.';

  @override
  String entityOpenSeatsOwner(String name) {
    return 'De $name';
  }

  @override
  String entityFormPickTitle(String name) {
    return '$name: elige una forma';
  }

  @override
  String entityEntered(String name) {
    return '$name está dentro.';
  }

  @override
  String entityLeft(String name) {
    return 'Fuera de $name.';
  }

  @override
  String entityUnseated(String name) {
    return '$name ha salido.';
  }

  @override
  String entityInsideTitle(String name) {
    return 'Dentro de $name';
  }

  @override
  String get entityOrdersTitle => 'Órdenes sin piloto';

  @override
  String get entityOrderSaved => 'Orden dada.';

  @override
  String get entitySlotsTitle => 'Huecos de armas';

  @override
  String get entityWindowOpen => 'Ventana de cambio abierta';

  @override
  String get entityWindowClosed => 'Ventana de cambio cerrada';

  @override
  String get entityWindowLongRest => 'se abre tras un descanso largo';

  @override
  String get entityWindowShortOrLong =>
      'se abre tras un descanso corto o largo';

  @override
  String get entityWindowAny => 'cambios en cualquier momento';

  @override
  String get entityWindowClose => 'Cerrar ventana';

  @override
  String get entityWindowCloseDone =>
      'Ventana cerrada hasta el próximo descanso.';

  @override
  String entitySlotCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count huecos',
      one: '1 hueco',
    );
    return '$_temp0';
  }

  @override
  String get entitySlotWeapons => 'armas';

  @override
  String get entitySlotMartial => 'armas marciales';

  @override
  String get entitySlotSimple => 'armas sencillas';

  @override
  String get entitySlotMelee => 'cuerpo a cuerpo';

  @override
  String get entitySlotRanged => 'a distancia';

  @override
  String get entitySlotTwoHanded => 'empuñada a dos manos';

  @override
  String entitySlotEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count huecos libres',
      one: '1 hueco libre',
    );
    return '$_temp0';
  }

  @override
  String get entitySlotInstall => 'Instalar';

  @override
  String get entitySlotUninstall => 'Desinstalar';

  @override
  String get entitySlotEnhance => 'Mejorar';

  @override
  String entityInstallPickTitle(String slot) {
    return 'Instalar un arma en $slot';
  }

  @override
  String get entityInstallNone =>
      'Ningún objeto del inventario cabe en este hueco.';

  @override
  String entityInstalled(String item) {
    return '$item instalado.';
  }

  @override
  String entityUninstalled(String item) {
    return '$item vuelve al inventario.';
  }

  @override
  String entityEnhancementOf(String name) {
    return 'Mejora: $name';
  }

  @override
  String entityEnhancePickTitle(String item) {
    return 'Mejorar $item';
  }

  @override
  String entityEnhanced(String upgrade, String item) {
    return '$upgrade aplicada a $item.';
  }

  @override
  String entityInstalledIn(String name) {
    return 'Instalado en $name';
  }

  @override
  String get entityUpgradesTitle => 'Mejoras';

  @override
  String entityUpgradeLevel(int level) {
    return 'nivel $level';
  }

  @override
  String entityUpgradeUses(int left, int max, String recharge) {
    return '$left/$max usos · $recharge';
  }

  @override
  String get entityTogglesTitle => 'Configuraciones';

  @override
  String get entityToggleBlocks => 'impide entrar';

  @override
  String entityToggleOn(String name) {
    return '$name activado.';
  }

  @override
  String entityToggleOff(String name) {
    return '$name desactivado.';
  }

  @override
  String get entityRepairsTitle => 'Reparaciones';

  @override
  String entityRepairQuickLine(String time, String effect) {
    return '$time: $effect';
  }

  @override
  String get entityRepairShortRest => 'descanso corto: gastar dados de golpe';

  @override
  String get entityRepairLongRest => 'descanso largo: PG completos';

  @override
  String entityReplacementCost(String cost) {
    return 'reemplazo: $cost';
  }

  @override
  String get entityAttackAbility => 'Característica';

  @override
  String entityAttackAbilitySaved(String ability) {
    return 'Los ataques usan $ability.';
  }

  @override
  String combatantEntityArmorClass(int value) {
    return 'CA $value';
  }

  @override
  String combatantEntityHp(int current, int max) {
    return 'PG $current / $max';
  }

  @override
  String restRequestEntityRepair(String name) {
    return 'Reparar $name con dados de golpe';
  }

  @override
  String get companionChoicesTitle => 'Elecciones del compañero';

  @override
  String get companionAbilityLabel => 'Característica';

  @override
  String get companionArchetypeLabel => 'Arquetipo';

  @override
  String companionAbilityChosen(String ability) {
    return 'Característica: $ability';
  }

  @override
  String companionArchetypeChosen(String archetype) {
    return 'Arquetipo: $archetype';
  }

  @override
  String companionHitDiceShort(String dice) {
    return 'Dados de golpe $dice';
  }

  @override
  String get companionHitDiceButton => 'Tirar los dados de golpe nuevos';

  @override
  String companionHitDiceTitle(String dice) {
    return 'Tirada de dados de golpe ($dice)';
  }

  @override
  String companionHitDiceLabel(int min, int max) {
    return 'Total tirado ($min–$max)';
  }

  @override
  String companionHitDiceInvalid(int min, int max) {
    return 'Indica un total entre $min y $max.';
  }

  @override
  String companionImprovementsButton(int count) {
    return 'Mejoras de característica ($count)';
  }

  @override
  String companionImprovementsTitle(String name) {
    return 'Mejoras de $name';
  }

  @override
  String companionImprovementsLeft(int points) {
    return '$points puntos por repartir (+2 a una característica o +1 a dos por mejora)';
  }

  @override
  String get companionImprovementsLess => 'Quitar un punto';

  @override
  String get companionImprovementsMore => 'Añadir un punto';

  @override
  String get companionSaveDcShort => 'CD';

  @override
  String companionSaveDcOf(String name) {
    return 'CD de $name';
  }

  @override
  String companionAttackSave(int dc, String ability) {
    return 'Salvación CD $dc de $ability';
  }

  @override
  String get changeDetailsCompanionAbility => 'Característica';

  @override
  String get changeDetailsCompanionArchetype => 'Arquetipo';

  @override
  String get changeDetailsCompanionHitDice => 'Tirada de dados de golpe';

  @override
  String get countersTitle => 'Contadores';

  @override
  String counterSetTitle(String name) {
    return 'Fijar $name';
  }

  @override
  String get counterSetLabel => 'Valor';

  @override
  String get counterSetTooltip => 'Fijar el valor';

  @override
  String get counterIncrease => 'Sumar uno';

  @override
  String get counterDecrease => 'Restar uno';

  @override
  String counterValueSemantics(String name, int value, int max) {
    return '$name: $value de $max';
  }

  @override
  String counterThresholdMark(int at) {
    return '$at+';
  }

  @override
  String counterActive(String labels) {
    return 'Activo: $labels';
  }

  @override
  String counterCounts(String sources) {
    return 'Cuenta $sources';
  }

  @override
  String get counterSourceDamageTaken => 'daño recibido';

  @override
  String get counterSourceDamageDealt => 'daño infligido';

  @override
  String get counterSourceDamagePrevented => 'daño evitado';

  @override
  String counterResets(String when) {
    return 'Se reinicia: $when';
  }

  @override
  String counterIdleRounds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tras $count rondas sin eventos',
      one: 'tras 1 ronda sin eventos',
    );
    return '$_temp0';
  }

  @override
  String get counterUpdated => 'Contador actualizado.';

  @override
  String counterAddDealt(int amount, String names) {
    return 'Sumar $amount a $names';
  }

  @override
  String counterAdded(String names) {
    return 'Sumado a $names.';
  }

  @override
  String get counterPreventedLabel => 'Evitado';

  @override
  String get counterPreventedAdd => 'Sumar evitado';

  @override
  String companionTurn(String turn) {
    String _temp0 = intl.Intl.selectLogic(turn, {
      'ownerTurn': 'Actúa en tu turno',
      'beforeOrAfterOwner':
          'Actúa justo antes o justo después de ti, a tu elección',
      'other': '$turn',
    });
    return '$_temp0';
  }

  @override
  String companionCommand(String cost) {
    String _temp0 = intl.Intl.selectLogic(cost, {
      'none': 'Darle órdenes no cuesta nada',
      'bonusAction': 'Darle órdenes cuesta una acción adicional',
      'ownerActionForReactionAttack':
          'Tu acción o acción adicional le deja atacar con su reacción',
      'other': '$cost',
    });
    return '$_temp0';
  }

  @override
  String companionCommandOncePerTurn(String command) {
    return '$command, una vez por turno';
  }

  @override
  String get companionWithoutOrders => 'Sin órdenes';

  @override
  String get companionSharedTitle =>
      'Compartido por todos los compañeros cada ronda';

  @override
  String companionSharedLeft(String label, int left, int count) {
    return '$label: $left de $count';
  }

  @override
  String get companionSharedSpend => 'Gastar';

  @override
  String companionSpellChannel(String excludeTouch) {
    String _temp0 = intl.Intl.selectLogic(excludeTouch, {
      'true': 'Puedes lanzar tus conjuros a través de él, salvo los de alcance de toque',
      'other': 'Puedes lanzar tus conjuros a través de él',
    });
    return '$_temp0';
  }

  @override
  String spellsThroughCompanion(String name) {
    return 'A través de $name';
  }

  @override
  String get sheetSummarySenses => 'Sentidos';

  @override
  String get sheetSummaryAttacksPerAction => 'Ataques por acción';

  @override
  String panelResultCounter(String name, int value, int total) {
    return '$name: +$value (ahora $total).';
  }

  @override
  String get counterActionFree => 'Gratuita';

  @override
  String counterActionUses(int current, int max) {
    return '$current/$max usos';
  }

  @override
  String counterActionResult(
    String name,
    int value,
    String counter,
    int total,
  ) {
    return '$name: +$value a $counter ($total)';
  }

  @override
  String counterActionTooltip(String amount, String counter) {
    return 'Suma $amount a $counter';
  }

  @override
  String catalogBeastNameWithUsage(String name, String usage) {
    return '$name ($usage)';
  }

  @override
  String catalogBeastUsageRechargeRange(int min, int sides) {
    return 'Recarga $min–$sides';
  }

  @override
  String catalogBeastUsageRechargeOn(int value) {
    return 'Recarga $value';
  }

  @override
  String catalogBeastUsagePerDay(int max) {
    return '$max/día';
  }

  @override
  String catalogBeastUsageShortRest(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max usos, se recargan tras un descanso corto o largo',
      one: 'Se recarga tras un descanso corto o largo',
    );
    return '$_temp0';
  }

  @override
  String catalogBeastUsageLongRest(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max usos, se recargan tras un descanso largo',
      one: 'Se recarga tras un descanso largo',
    );
    return '$_temp0';
  }

  @override
  String catalogBeastUsageOther(int max, String recharge) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: '$max usos ($recharge)',
      one: '1 uso ($recharge)',
    );
    return '$_temp0';
  }

  @override
  String get catalogOptionTitle => 'Opción';

  @override
  String get catalogOptionSet => 'Conjunto';

  @override
  String get catalogOptionCategory => 'Categoría';

  @override
  String get catalogOptionPrerequisites => 'Requisitos';

  @override
  String get catalogOptionTrigger => 'Se activa';

  @override
  String get catalogOptionRepeatable => 'Se puede elegir más de una vez.';

  @override
  String get dnd5eNoticeNewDay => 'Amanece un nuevo día';

  @override
  String dnd5eNoticeTurn(String name) {
    return 'Turno de $name';
  }

  @override
  String panelBoxesTitleDie(String title, String die) {
    return '$title ($die)';
  }

  @override
  String panelBoxesSemantics(String title, int current, int max) {
    return '$title: quedan $current de $max';
  }

  @override
  String get panelStateEndsOnTurn => 'Termina al pasar el turno';

  @override
  String get panelStateEndsOnEncounter => 'Termina con el combate';

  @override
  String panelStateRounds(int rounds) {
    return '$rounds asaltos';
  }

  @override
  String panelTargetConcentration(String label) {
    return '$label · concentración';
  }

  @override
  String get panelTargetRemove => 'Quitar';

  @override
  String get panelTargetChoose => 'Elegir objetivo';

  @override
  String panelTargetTitle(String label) {
    return '¿Quién es el objetivo de $label?';
  }

  @override
  String get panelTargetFree => 'Otra criatura';

  @override
  String get panelTargetConfirm => 'Marcar';

  @override
  String panelStoredRollUse(int value) {
    return 'Usar el $value guardado';
  }

  @override
  String get panelStoredRollsEmpty => 'No quedan tiradas guardadas';

  @override
  String panelStoredRollsPending(String die) {
    return 'Tira $die tras el descanso y anota los resultados en Para hacer';
  }

  @override
  String panelCastFrom(int level) {
    return 'Tus conjuros llegan en el nivel $level';
  }

  @override
  String panelCastLevel(int level) {
    return 'Nivel $level';
  }

  @override
  String panelCastCost(int hitPoints) {
    return '−$hitPoints PG';
  }

  @override
  String panelCastSummary(int hpFrom, int hpTo, int usesFrom, int usesTo) {
    return 'PG $hpFrom → $hpTo · usos $usesFrom → $usesTo';
  }

  @override
  String get panelCastSpell => '¿Qué conjuro? (opcional)';

  @override
  String get panelCastConfirm => 'Lanzar';

  @override
  String panelResultHitPointCast(int value) {
    return 'Lanzas pagando $value PG';
  }

  @override
  String panelResultStoredRoll(int value) {
    return 'Tirada guardada usada: $value';
  }

  @override
  String get vitalsAdjust => '± PG';

  @override
  String get vitalsAdjustTitle => 'Cambiar puntos de golpe';

  @override
  String get vitalsAdjustHint => '−7 o +5';

  @override
  String get vitalsAdjustApply => 'Aplicar';
}
