import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';

import 'combat_view.dart';

mixin CombatViewSelection on ConsumerState<CombatView> {
  CombatSection? selectedSection;

  final snap = FloatingHeaderSnapConfiguration();

  double headerHeight = 96;

  String get preference => combatSectionPreference(widget.character.id);

  CombatSection? storedSection() {
    try {
      final name = ref.read(localPreferencesProvider)?.getString(preference);
      return CombatSection.values.where((s) => s.name == name).firstOrNull;
    } catch (_) {
      return null;
    }
  }

  void selectSection(CombatSection section) {
    setState(() => selectedSection = section);
    try {
      ref.read(localPreferencesProvider)?.setString(preference, section.name);
    } catch (_) {}
  }

  void headerMeasured(Size size) {
    if (size.height == headerHeight) return;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => headerHeight = size.height);
    });
  }
}
