import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../l10n/dnd5e_l10n.dart';
import '../../catalog/domain/catalog_format.dart';
import '../domain/character_format.dart';
import '../models.dart';

class BreathWeaponCard extends StatelessWidget {
  const BreathWeaponCard({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final weapon = character.sheet.breathWeapon!;
    return Column(
      key: const Key('breath-weapon'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetBreathTitle),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(weapon.name, style: theme.textTheme.titleMedium),
                  Text(
                    [
                      if (weapon.dice.isNotEmpty)
                        l.sheetBreathDamage(weapon.dice, damageTypeLabel(weapon.damageType)),
                      if (weapon.area.isNotEmpty) weapon.area,
                      if (weapon.saveAbility.isNotEmpty)
                        l.sheetBreathSave(abilityLabel(l, weapon.saveAbility)),
                    ].join(' · '),
                    key: const Key('breath-weapon-text'),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            StatValue(
              statKey: 'breath-weapon-dc',
              text: l.sheetDcValue(weapon.dc),
              textKey: const Key('breath-weapon-dc'),
              title: l.sheetBreathDcTitle(weapon.name),
              totalText: '${weapon.dc}',
              breakdown: character.sheet.breakdown('breathWeapon.dc'),
              style: theme.textTheme.titleLarge,
            ),
          ],
        ),
      ],
    );
  }
}
