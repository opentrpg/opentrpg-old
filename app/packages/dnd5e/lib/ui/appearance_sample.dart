import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/features/settings/ui/appearance_sample_scope.dart';

import '../characters/domain/class_theme.dart';
import '../l10n/dnd5e_l10n.dart';

class Dnd5eAppearanceSample extends StatelessWidget {
  const Dnd5eAppearanceSample({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final numeric = AppearanceSampleScope.numericOf(context);
    final wizard = classThemeOf('wizard');
    final armorClass = ValueBreakdown(
      total: 15,
      parts: [
        BreakdownPart(source: 'base', label: strings.appearancePreviewBase, value: 10),
        BreakdownPart(source: 'ability', label: strings.appearancePreviewDexterity, value: 3),
        BreakdownPart(source: 'item', label: strings.appearancePreviewRing, value: 2),
      ],
    );
    final accent = !context.appStyle.classColors
        ? tokens.ember
        : readableOn(
            wizard.accent(theme.brightness),
            [tokens.stone, tokens.stoneRaised],
            toward: tokens.bone,
            ratio: 3,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            AppIcon(wizard.icon, key: const Key('appearance-preview-class-icon'), color: accent),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.appearancePreviewTitle,
                    key: const Key('appearance-preview-title'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    strings.appearancePreviewClass,
                    style: theme.textTheme.bodySmall?.copyWith(color: accent),
                  ),
                ],
              ),
            ),
            Text(strings.appearancePreviewArmorShort),
            StatValue(
              statKey: 'preview.ac',
              text: '15',
              title: strings.appearancePreviewArmorTitle,
              breakdown: armorClass,
              style: theme.textTheme.titleMedium?.merge(numeric),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _hitPoints(strings, theme, tokens, numeric),
        const SizedBox(height: 10),
        _effects(strings, theme, tokens),
      ],
    );
  }

  Widget _hitPoints(
    Dnd5eLocalizations strings,
    ThemeData theme,
    AppTokens tokens,
    TextStyle numeric,
  ) => Row(
    children: [
      AppIcon(AppIcons.heart, size: 18, color: tokens.bloodText),
      const SizedBox(width: 6),
      Text(
        strings.appearancePreviewHp,
        style: theme.textTheme.labelLarge?.copyWith(color: tokens.boneMuted),
      ),
      const SizedBox(width: 6),
      Text('27 / 31', style: theme.textTheme.titleMedium?.merge(numeric)),
      const SizedBox(width: 10),
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: 27 / 31,
            minHeight: 6,
            color: tokens.mossText,
            backgroundColor: tokens.stoneRaised,
          ),
        ),
      ),
    ],
  );

  Widget _effects(Dnd5eLocalizations strings, ThemeData theme, AppTokens tokens) => Row(
    children: [
      Expanded(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: strings.appearancePreviewHealing,
                style: TextStyle(color: tokens.mossText),
              ),
              const TextSpan(text: ' · '),
              TextSpan(
                text: strings.appearancePreviewDamage,
                style: TextStyle(color: tokens.bloodText),
              ),
              const TextSpan(text: ' · '),
              TextSpan(
                text: strings.appearancePreviewMagic,
                style: TextStyle(color: tokens.arcaneText),
              ),
            ],
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelLarge,
        ),
      ),
      const SizedBox(width: 8),
      FilledButton(
        key: const Key('appearance-preview-action'),
        onPressed: () {},
        child: Text(strings.appearancePreviewAction),
      ),
    ],
  );
}
