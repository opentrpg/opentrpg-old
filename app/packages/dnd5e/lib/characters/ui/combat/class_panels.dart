import 'package:material_ui/material_ui.dart';

import '../../models.dart';
import 'panel_host/panel_host.dart';

export 'panel_host/panel_host.dart';

class ClassPanelGroups extends StatelessWidget {
  const ClassPanelGroups({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;

  @override
  Widget build(BuildContext context) {
    final classes = serverPanelClassesOf(character);
    if (classes.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final index in classes)
          ServerPanelGroup(character: character, classIndex: index, canEdit: canEdit, isDm: isDm),
      ],
    );
  }
}
