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
}
