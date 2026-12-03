import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models.dart';

class ClassPanelContext {
  const ClassPanelContext({
    required this.character,
    required this.panel,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterDetail character;
  final ClassPanel panel;
  final bool canEdit;
  final bool isDm;

  String get classIndex => panel.classIndex;
  int get level => panel.level;
}

typedef ClassRowsBuilder = List<Widget> Function(ClassPanelContext panel, WidgetRef ref);

class ClassPanelSpec {
  const ClassPanelSpec({required this.actions, this.more, this.spells});

  final ClassRowsBuilder actions;
  final ClassRowsBuilder? more;
  final ClassRowsBuilder? spells;
}
