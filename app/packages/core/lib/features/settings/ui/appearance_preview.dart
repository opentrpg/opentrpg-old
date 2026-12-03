import 'package:flutter/material.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/ui/breakdown.dart';
import '../../../core/ui/stat_value.dart';
import '../../../l10n/core_l10n.dart';
import '../data/appearance_controller.dart';

class AppearancePreview extends StatelessWidget {
  const AppearancePreview({
    super.key,
    required this.settings,
    required this.brightness,
    this.sample,
  });

  final AppearanceSettings settings;
  final Brightness brightness;
  final SystemAccent? sample;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final armorClass = ValueBreakdown(
      total: 15,
      parts: [
        BreakdownPart(source: 'base', label: strings.appearancePreviewBase, value: 10),
        BreakdownPart(source: 'ability', label: strings.appearancePreviewDexterity, value: 3),
        BreakdownPart(source: 'item', label: strings.appearancePreviewRing, value: 2),
      ],
    );
    final fonts = settings.fonts;
    final data = AppTheme.build(
      brightness,
      palette: settings.palette,
      fonts: fonts,
      style: settings.style,
      activateFonts: false,
    );
    final tokens = data.extension<AppTokens>()!;
    final numeric = AppTypography.numericOf(fonts);
    return Theme(
      data: data,
      child: Builder(
        builder: (context) {
          final theme = Theme.of(context);
          final sample = this.sample;
          final accent = sample == null || !context.appStyle.classColors
              ? context.tokens.ember
              : readableOn(
                  sample.of(theme.brightness),
                  [tokens.stone, tokens.stoneRaised],
                  toward: tokens.bone,
                  ratio: 3,
                );
          return GrainBackground(
            key: const Key('appearance-preview-area'),
            child: Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: RuneCard(
                key: const Key('appearance-preview'),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        AppIcon(
                          sample?.icon ?? AppIcons.d20,
                          key: const Key('appearance-preview-class-icon'),
                          color: accent,
                        ),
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
                    Row(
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
                    ),
                    const SizedBox(height: 10),
                    Row(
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
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
