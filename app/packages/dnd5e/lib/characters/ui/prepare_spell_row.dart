import 'package:material_ui/material_ui.dart';

import '../../catalog/domain/catalog_format.dart';
import '../../catalog/ui/catalog_detail_links.dart';
import '../../i18n/glossary.dart' show schoolLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/action_type.dart';
import '../../ui/spell_category.dart';
import '../models.dart';

class PrepareSpellRow extends StatelessWidget {
  const PrepareSpellRow({
    super.key,
    required this.spell,
    required this.selected,
    required this.onToggle,
  });

  final PreparationSpell spell;
  final bool selected;
  final void Function(bool on)? onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final s = spell;
    final toggle = onToggle;
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      enabled: toggle != null,
      onTap: toggle == null ? null : () => toggle(!selected),
      leading: SpellCategoryIcon(s.category),
      title: Text(s.name),
      subtitle: CastingTimeSubtitle(
        castingTime: s.castingTime,
        text: [
          spellLevelLabel(l, s.level),
          if (s.school case final school?) schoolLabel(school),
          if (s.concentration) l.prepareSpellsConcentration,
          if (s.ritual) l.prepareSpellsRitual,
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DetailInfoButton(
            key: Key('detail-spell-${s.index}'),
            onPressed: () => openSpellDetail(context, s.index),
          ),
          Checkbox(value: selected, onChanged: toggle == null ? null : (on) => toggle(on ?? false)),
        ],
      ),
    );
  }
}
