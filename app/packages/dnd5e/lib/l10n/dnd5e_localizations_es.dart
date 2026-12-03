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
  String get combatItemsLoadError => 'No se pudo cargar el inventario. Reintentar';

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
  String get partyRosterEmpty => 'No hay personajes activos en la campaña.';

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
  String get campaignRulesStarterFeatsOn => 'Dotes iniciales activadas.';

  @override
  String get campaignRulesStarterFeatsOff => 'Dotes iniciales desactivadas.';

  @override
  String get campaignRulesForbidden =>
      'Solo el dueño o un DM pueden cambiar las reglas de la campaña.';

  @override
  String get campaignRulesStarterFeats => 'Dotes iniciales';

  @override
  String get campaignRulesStarterFeatsHint =>
      'Al crear un personaje, ofrece elegir una dote inicial de los paquetes activos (opcional, solo a nivel 1).';

  @override
  String levelUpCardTitle(String level) {
    return '¡Puedes subir a nivel $level!';
  }

  @override
  String get levelUpCardGranted => 'El DM te ha concedido un nivel.';

  @override
  String get levelUpCardOpen => 'Subir de nivel';

  @override
  String get partyWhoAll => 'todo el grupo';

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
  String get partyMessageSent => 'Mensaje enviado.';

  @override
  String get partyMessagesSent => 'Mensajes enviados.';

  @override
  String get partyTitle => 'Grupo';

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
      other: 'Faltan las iniciativas de $count jugadores: escribe sus tiradas en sus filas.',
      one: 'Falta la iniciativa de un jugador: escribe su tirada en su fila.',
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
    return 'Tira la de los monstruos y los PNJ ($shortcut); la de los jugadores se escribe en su fila';
  }

  @override
  String get encounterRollButton => 'Tirar iniciativa';

  @override
  String get encounterNobodyTitle => 'Nadie en combate';

  @override
  String get encounterNobodyMessage => 'Empieza con el grupo y después suma los monstruos.';

  @override
  String get encounterAddParty => 'Sumar al grupo';

  @override
  String get encounterAddCreature => '+ Monstruo';

  @override
  String get encounterAddNpc => '+ PNJ';

  @override
  String get encounterAddCharacter => '+ Personaje';

  @override
  String get encounterShortcutShiftT => 'Mayús+T';

  @override
  String get encounterShortcutShiftI => 'Mayús+I';

  @override
  String get encounterHintGroupFight => 'Combate';

  @override
  String get encounterHintGroupWindows => 'Ventanas de la mesa';

  @override
  String get encounterHintNext => 'Siguiente turno (el primero, si aún no empezó)';

  @override
  String get encounterHintPrevious => 'Turno anterior';

  @override
  String get encounterHintRoll => 'Tirar la iniciativa de los monstruos y los PNJ';

  @override
  String get encounterHintEscWide => 'Cerrar la hoja abierta o la ventana en primer plano';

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
  String get encounterHintDividers => 'Cambiar el ancho del panel y el alto de cada ventana fijada';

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
  String get toolRailHelpInitiativeNextDoes => 'pasa al que sigue; el primero, si aún no empezó.';

  @override
  String get toolRailHelpInitiativeRollDoes =>
      'tira la de los monstruos y los PNJ; la de los jugadores se escribe en su fila.';

  @override
  String get toolRailHelpInitiativeEndDoes =>
      'saca a los monstruos y deja al grupo listo para el próximo.';

  @override
  String get toolRailHelpFilter => 'Filtro';

  @override
  String get toolRailHelpFilterDoes => 'muestra solo a los aliados, los neutrales o los enemigos.';

  @override
  String get toolRailHelpRow => 'Una fila';

  @override
  String get toolRailHelpRowDoes =>
      'abre su hoja a la derecha; Ctrl+clic suma otro y Mayús+clic, un tramo.';

  @override
  String get toolRailHelpAdd => '+ Monstruo, + PNJ, + Personaje';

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
  String get toolRailHelpInCombatDoes => 'ya está peleando: no se suma dos veces.';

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
  String get toolRailHelpAnotherDoes => 'inventa otro nombre (y otra raza, si no está fija).';

  @override
  String get toolRailHelpPadlock => 'Candado';

  @override
  String get toolRailHelpPadlockDoes => 'fija la raza: \"Otro\" solo cambia el nombre.';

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
  String get toolRailHelpImagesAddDoes => 'elige un archivo y lo suma a la lista.';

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
  String get toolRailHelpImageRemoveDoes => 'la quita de la lista (el archivo no se toca).';

  @override
  String get toolRailHelpBring => 'Llevar a la mesa';

  @override
  String get toolRailHelpBringDoes => 'en el mapa, vuelve a poner el mapa en el proyector.';

  @override
  String get toolRailHelpRollsPurpose =>
      'El historial de las tiradas de los jugadores, en vivo: quién tiró, para qué y cuánto sacó, con la hora. El servidor recuerda las últimas de la campaña hasta que se reinicia.';

  @override
  String get toolRailHelpRollsTotal => 'Número a la derecha';

  @override
  String get toolRailHelpRollsTotalDoes => 'el total; dorado si fue crítico, rojo si fue pifia.';

  @override
  String get toolRailHelpRollsDetail => 'Debajo del nombre';

  @override
  String get toolRailHelpRollsDetailDoes => 'la hora, la expresión y los dados que salieron.';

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
  String get attitudeLocked => 'Los personajes de los jugadores siempre son aliados';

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
  String combatantSheetFeet(int speed) {
    return '$speed pies';
  }

  @override
  String get combatantSheetInitiative => 'Iniciativa';

  @override
  String get combatantSheetLoadError => 'No se pudo cargar la ficha de la criatura.';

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
  String get addCreatureSearch => 'Buscar por nombre o tipo';

  @override
  String get addCreatureLoadError => 'No se pudo cargar el compendio. Reintentar';

  @override
  String get addCreatureNone => 'Ninguna criatura coincide.';

  @override
  String addCreatureSubtitle(String type, String rating, int armorClass, int hitPoints) {
    return '$type · VD $rating · CA $armorClass · $hitPoints PG';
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
  String addCharacterTitle(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {'npc': 'Añadir PNJ', 'other': 'Añadir personaje'});
    return '$_temp0';
  }

  @override
  String get addCharacterLoadError => 'No se pudo cargar el grupo.';

  @override
  String addCharacterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'npc': 'No quedan PNJ activos fuera del combate. Los PNJ son los personajes de la campaña sin jugador.',
      'other': 'Todos los personajes activos ya están en el combate.',
    });
    return '$_temp0';
  }

  @override
  String addCharacterNpcLevel(int level) {
    return 'PNJ · Nivel $level';
  }

  @override
  String addCharacterPlayerLevel(String player, int level) {
    return '$player · Nivel $level';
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
  String get charactersWindowLoadError => 'No se pudo cargar. Reintentar';

  @override
  String get charactersWindowEmptyTitle => 'Sin personajes';

  @override
  String get charactersWindowEmptyMessage => 'La campaña no tiene personajes activos.';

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
  String get npcGeneratorRacesError => 'No se pudieron cargar las razas. Reintentar';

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
  String get npcGeneratorLater => 'La clase, el lugar y el resto se completan después, en su hoja.';

  @override
  String get npcGeneratorSave => 'Guardar';

  @override
  String get npcGeneratorSaveJoin => 'Guardar y sumar al combate';

  @override
  String get projectorImagesDesktopOnly => 'El proyector solo está en la app de escritorio.';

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
}
