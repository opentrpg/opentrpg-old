import 'package:material_ui/material_ui.dart';

import 'package:opentrpg_core/core/ui/conditioned_entry.dart';

import '../../catalog/ui/detail_widgets.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../domain/class_theme.dart';
import '../models.dart';
import 'combat/combat_rows.dart' show ClampedDescription;
import 'character_features.dart' show rechargeLabelOf;

class FeatsSection extends StatelessWidget {
  const FeatsSection({super.key, required this.character});

  final CharacterDetail character;

  String _subtitle(Dnd5eLocalizations l, CharacterFeat feat) {
    final where = feat.level == 0
        ? l.sheetFeatsOrigin
        : character.classes.length > 1
        ? l.sheetFeatsClassLevel(_className(feat.classIndex), feat.level)
        : l.sheetFeatsLevel(feat.level);
    return [
      where,
      if (feat.ability != null) l.sheetFeatsAbility(abilityAbbreviation(l, feat.ability!)),
    ].join(' · ');
  }

  String _className(String? classIndex) =>
      classThemes[classIndex]?.labelEs ??
      character.classes
          .where((c) => c.classIndex == classIndex)
          .map((c) => c.className)
          .firstOrNull ??
      classIndex ??
      '';

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final feats = character.feats;
    return Column(
      key: const Key('sheet-feats'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(l.sheetFeatsTitle),
        if (feats.isEmpty) Text(l.sheetFeatsNone),
        for (final feat in feats)
          if (feat.requirements.isEmpty && feat.trigger == null && feat.uses == null)
            ExpandableEntry(
              key: Key('sheet-feat-${feat.index}'),
              title: feat.name,
              subtitle: _subtitle(l, feat),
              description: [
                if (feat.prerequisitesText != null)
                  l.sheetFeatsRequirement(feat.prerequisitesText!),
                ...feat.description,
              ],
              emptyText: l.sheetFeatsMissing,
            )
          else
            ConditionedEntry(
              key: Key('sheet-feat-${feat.index}'),
              keyPrefix: 'feat-${feat.index}',
              title: feat.name,
              subtitle: _subtitle(l, feat),
              trigger: feat.trigger,
              requirements: feat.requirements,
              gm: context.l5e.gameMasterShort,
              uses: feat.uses,
              rechargeLabel: (recharge) => rechargeLabelOf(l, recharge),
              description: feat.description.isEmpty
                  ? Text(l.sheetFeatsMissing)
                  : ClampedDescription(
                      feat.description.join('\n\n'),
                      title: feat.name,
                      textKey: ValueKey('feat-${feat.index}-description'),
                    ),
            ),
      ],
    );
  }
}
