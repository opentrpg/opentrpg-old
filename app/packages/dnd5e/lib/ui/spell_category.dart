import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import '../l10n/dnd5e_l10n.dart';

enum SpellCategory {
  healing('Healing', AppIcons.drop),
  damage('Damage', AppIcons.flame),
  control('Control', AppIcons.chains),
  buff('Buff', AppIcons.sparkles),
  defense('Defense', AppIcons.shield),
  utility('Utility', AppIcons.compass),
  summoning('Summoning', AppIcons.rune);

  const SpellCategory(this.apiValue, this.icon);

  final String apiValue;
  final AppIcons icon;

  String get label => labelOf(lookupDnd5eLocalizations(deviceLocale()));

  String labelOf(Dnd5eLocalizations l) => switch (this) {
    healing => l.spellCategoryHealing,
    damage => l.spellCategoryDamage,
    control => l.spellCategoryControl,
    buff => l.spellCategoryBuff,
    defense => l.spellCategoryDefense,
    utility => l.spellCategoryUtility,
    summoning => l.spellCategorySummoning,
  };

  Color color(AppTokens tokens) => switch (this) {
    healing => tokens.moss,
    damage => tokens.blood,
    control => tokens.arcane,
    buff => tokens.bone,
    defense => tokens.bone,
    utility => tokens.boneMuted,
    summoning => tokens.ember,
  };

  static SpellCategory? fromApi(String? value) {
    for (final c in values) {
      if (c.apiValue == value) return c;
    }
    return null;
  }
}

class SpellCategoryIcon extends StatelessWidget {
  const SpellCategoryIcon(this.category, {super.key, this.size = 20});

  final String? category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final value = SpellCategory.fromApi(category);
    if (value == null) return const SizedBox.shrink();
    final label = value.labelOf(context.l5e);
    return Tooltip(
      message: label,
      child: AppIcon(
        value.icon,
        key: Key('spell-category-${value.apiValue}'),
        size: size,
        color: value.color(context.tokens),
        semanticLabel: label,
      ),
    );
  }
}
