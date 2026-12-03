import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/contrast.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../l10n/dnd5e_l10n.dart';
import 'action_type_chip.dart';

export 'action_type_chip.dart';

enum ActionKind {
  action,
  bonusAction,
  reaction,
  other;

  String get label => labelOf(lookupDnd5eLocalizations(deviceLocale()));

  String labelOf(Dnd5eLocalizations l) => switch (this) {
    action => l.actionTypeAction,
    bonusAction => l.actionTypeBonusAction,
    reaction => l.actionTypeReaction,
    other => l.actionTypeOther,
  };

  AppIcons get icon => switch (this) {
    action => AppIcons.actionMain,
    bonusAction => AppIcons.actionBonus,
    reaction => AppIcons.actionReaction,
    other => AppIcons.actionFree,
  };

  Color color(AppTokens t) => switch (this) {
    action => t.ember,
    bonusAction => bonusActionTone(t),
    reaction => t.arcane,
    other => t.boneMuted,
  };

  static Color bonusActionTone(AppTokens t) {
    final base = HSLColor.fromColor(t.ember);
    final taken = [
      for (final c in [t.ember, t.arcane, t.moss, t.blood, t.oldGold]) HSLColor.fromColor(c).hue,
    ];
    double distance(double a, double b) {
      final d = (a - b).abs() % 360;
      return d > 180 ? 360 - d : d;
    }

    double gap(double hue) => taken.map((h) => distance(hue, h)).reduce(math.min);
    var best = 0.0;
    for (var hue = 0.0; hue < 360; hue += 5) {
      if (gap(hue) > gap(best)) best = hue;
    }
    return base.withHue(best).toColor();
  }

  Color textColor(AppTokens t) {
    final base = switch (this) {
      action => t.emberText,
      bonusAction => bonusActionTone(t),
      reaction => t.arcaneText,
      other => t.boneMuted,
    };
    final tint = color(t).withValues(alpha: ActionTypeChip.backgroundAlpha);
    return readableOn(base, [
      for (final surface in [t.obsidian, t.stone, t.stoneRaised]) Color.alphaBlend(tint, surface),
    ], toward: t.bone);
  }

  static ActionTiming fromCastingTime(String? castingTime, {Dnd5eLocalizations? l}) {
    final text = (castingTime ?? '').trim();
    final lower = text.toLowerCase();
    if (lower == '1 action') return const ActionTiming(ActionKind.action);
    if (lower == '1 bonus action') return const ActionTiming(ActionKind.bonusAction);
    if (lower.startsWith('1 reaction')) {
      final comma = text.indexOf(',');
      final note = comma < 0 ? '' : text.substring(comma + 1).trim();
      return ActionTiming(ActionKind.reaction, note: note.isEmpty ? null : note);
    }
    final duration = RegExp(r'^(\d+)\s+(minutes?|hours?)$').firstMatch(lower);
    if (duration != null) {
      final loc = l ?? lookupDnd5eLocalizations(deviceLocale());
      final n = int.parse(duration.group(1)!);
      final label = duration.group(2)!.startsWith('minute')
          ? loc.actionTypeMinutes(n)
          : loc.actionTypeHours(n);
      return ActionTiming(ActionKind.other, text: label, long: true);
    }
    return ActionTiming(ActionKind.other, text: text.isEmpty ? null : text);
  }
}

@immutable
class ActionTiming {
  const ActionTiming(this.kind, {this.text, this.note, this.long = false});

  final ActionKind kind;
  final String? text;
  final String? note;
  final bool long;

  AppIcons get icon => long ? AppIcons.actionTime : kind.icon;

  String get label => kind == ActionKind.other ? (text ?? kind.label) : kind.label;

  String labelOf(Dnd5eLocalizations l) =>
      kind == ActionKind.other ? (text ?? kind.labelOf(l)) : kind.labelOf(l);

  @override
  bool operator ==(Object other) =>
      other is ActionTiming &&
      other.kind == kind &&
      other.text == text &&
      other.note == note &&
      other.long == long;

  @override
  int get hashCode => Object.hash(kind, text, note, long);

  @override
  String toString() => 'ActionTiming($kind, $text, $note)';
}
