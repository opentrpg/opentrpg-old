import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models.dart';
import 'panel/panel_rows.dart';

int rageDamageBonusOf(CharacterDetail character) {
  final rows = character.combat.serverPanelOf('barbarian')?.rows ?? const <PanelRow>[];
  final raging = rows.any((r) => r is ActionRow && r.id == 'rage' && r.active);
  if (!raging) return 0;
  for (final r in rows) {
    if (r is NoteRow && r.id == 'rage-damage') return int.tryParse(r.values?['bonus'] ?? '') ?? 0;
  }
  return 0;
}

class WildShapeController extends Notifier<bool> {
  WildShapeController(this.characterId);

  final String characterId;

  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final wildShapeControllerProvider = NotifierProvider.family<WildShapeController, bool, String>(
  WildShapeController.new,
);
