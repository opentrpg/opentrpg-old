import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/motion_settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../data/appearance_controller.dart';
import 'appearance_choice.dart';
import 'appearance_font_option.dart';
import 'appearance_meanings.dart';
import 'appearance_palette.dart';
import 'appearance_preview.dart';

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final settings = ref.watch(appearanceProvider);
    final motion = ref.watch(motionSettingsProvider);
    final appearance = ref.read(appearanceProvider.notifier);
    final theme = Theme.of(context);
    final brightness = _effectiveBrightness(context, settings.themeMode);
    final system = ref.watch(defaultGameSystemUiProvider);
    final accent = system.accentColorTexts(context);
    return Scaffold(
      key: const Key('settings-appearance'),
      appBar: AppBar(
        title: Text(strings.appearanceTitle),
        actions: [
          TextButton(
            key: const Key('appearance-reset'),
            style: TextButton.styleFrom(foregroundColor: context.tokens.bone),
            onPressed: () {
              appearance.reset();
              ref.read(motionSettingsProvider.notifier).reset();
              showAppMessage(context, strings.appearanceResetDone);
            },
            child: Text(strings.appearanceReset),
          ),
        ],
      ),
      body: GrainBackground(
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            children: [
              AppearancePreview(settings: settings, brightness: brightness, system: system),
              Expanded(
                child: ListView(
                  key: const Key('appearance-options'),
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    SectionHeader(strings.appearanceSectionMode),
                    AppearanceChoice<ThemeMode>(
                      key: const Key('appearance-theme'),
                      selected: settings.themeMode,
                      onChanged: appearance.selectThemeMode,
                      options: [
                        (
                          ThemeMode.system,
                          strings.appearanceModeSystem,
                          AppIcons.gear,
                          'appearance-theme-system',
                        ),
                        (
                          ThemeMode.dark,
                          strings.appearanceModeDark,
                          AppIcons.moon,
                          'appearance-theme-dark',
                        ),
                        (
                          ThemeMode.light,
                          strings.appearanceModeLight,
                          AppIcons.sun,
                          'appearance-theme-light',
                        ),
                      ],
                    ),
                    SectionHeader(strings.appearanceSectionPalette),
                    AppearancePaletteGrid(
                      selected: settings.palette,
                      brightness: brightness,
                      onChanged: appearance.selectPalette,
                    ),
                    SectionHeader(strings.appearanceSectionMeanings),
                    const AppearanceMeanings(),
                    SectionHeader(strings.appearanceSectionTitleFont),
                    for (final font in TitleFont.values)
                      AppearanceFontOption(
                        key: Key('title-font-${font.name}'),
                        label: font.label,
                        sample: strings.appearanceTitleFontSample,
                        style: AppTypography.title(
                          fonts: AppFontSet(title: font, body: settings.bodyFont),
                        ),
                        selected: settings.titleFont == font,
                        onTap: () => appearance.selectTitleFont(font),
                      ),
                    SectionHeader(strings.appearanceSectionBodyFont),
                    for (final font in BodyFont.values)
                      AppearanceFontOption(
                        key: Key('body-font-${font.name}'),
                        label: font.label,
                        sample: system.bodyFontSample(context),
                        style: AppTypography.sans(
                          fonts: AppFontSet(title: settings.titleFont, body: font),
                        ),
                        selected: settings.bodyFont == font,
                        onTap: () => appearance.selectBodyFont(font),
                      ),
                    if (accent != null) ...[
                      SectionHeader(accent.section),
                      SwitchListTile(
                        key: const Key('appearance-class-colors'),
                        value: settings.classColors,
                        onChanged: appearance.setClassColors,
                        title: Text(accent.title),
                        subtitle: Text(accent.hint),
                      ),
                    ],
                    SectionHeader(strings.appearanceSectionTextSize),
                    AppearanceChoice<TextSizePreference>(
                      key: const Key('appearance-text-size'),
                      selected: settings.textSize,
                      onChanged: appearance.selectTextSize,
                      options: [
                        (
                          TextSizePreference.normal,
                          strings.appearanceTextSizeNormal,
                          AppIcons.book,
                          'appearance-text-normal',
                        ),
                        (
                          TextSizePreference.large,
                          strings.appearanceTextSizeLarge,
                          AppIcons.scroll,
                          'appearance-text-large',
                        ),
                        (
                          TextSizePreference.extraLarge,
                          strings.appearanceTextSizeExtraLarge,
                          AppIcons.spellbook,
                          'appearance-text-xlarge',
                        ),
                      ],
                    ),
                    SectionHeader(strings.appearanceSectionSurfaces),
                    SwitchListTile(
                      key: const Key('appearance-textures'),
                      value: settings.textures,
                      onChanged: appearance.setTextures,
                      title: Text(strings.appearanceTextures),
                      subtitle: Text(strings.appearanceTexturesHint),
                    ),
                    SectionHeader(strings.appearanceSectionMotion),
                    AppearanceChoice<MotionPreference>(
                      key: const Key('appearance-motion'),
                      selected: motion,
                      onChanged: ref.read(motionSettingsProvider.notifier).select,
                      options: [
                        (
                          MotionPreference.all,
                          strings.appearanceMotionAll,
                          AppIcons.sparkles,
                          'appearance-motion-all',
                        ),
                        (
                          MotionPreference.reduced,
                          strings.appearanceMotionReduced,
                          AppIcons.anchor,
                          'appearance-motion-reduced',
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(strings.appearanceMotionHint, style: theme.textTheme.bodySmall),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Brightness _effectiveBrightness(BuildContext context, ThemeMode mode) => switch (mode) {
  ThemeMode.dark => Brightness.dark,
  ThemeMode.light => Brightness.light,
  ThemeMode.system => MediaQuery.platformBrightnessOf(context),
};
