import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'entity_commands.dart';

Future<void> takeForm(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail c,
  EntityGrant grant,
) async {
  final l = context.l5e;
  var formIndex = grant.forms.length == 1 ? grant.forms.single.index : null;
  if (grant.forms.length > 1) {
    final picked = await showModalBottomSheet<EntityFormChoice>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          key: const Key('entity-form-picker'),
          shrinkWrap: true,
          children: [
            ListTile(title: Text(l.entityFormPickTitle(grant.name))),
            for (final form in grant.forms)
              ListTile(
                key: Key('entity-form-pick-${form.index}'),
                title: Text(form.name),
                onTap: () => Navigator.of(sheetContext).pop(form),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    formIndex = picked.index;
  }
  await runEntity(
    context,
    ref,
    (r) => r.enterForm(c.id, grant.key, formIndex: formIndex),
    success: l.entityFormTaken(grant.name),
  );
}
