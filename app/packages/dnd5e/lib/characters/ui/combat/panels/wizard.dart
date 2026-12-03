import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'arcane_recovery_row.dart';
import 'panel_support.dart';
import 'spellbook_row.dart';

export 'arcane_recovery_dialog.dart';
export 'arcane_recovery_row.dart';
export 'spellbook_row.dart';

const wizardPanel = ClassPanelSpec(actions: _actions, more: _more, spells: _spells);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) => const [];

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) => [ArcaneRecoveryRow(panel: panel)];

List<Widget> _spells(ClassPanelContext panel, WidgetRef ref) => [SpellbookRow(panel: panel)];
