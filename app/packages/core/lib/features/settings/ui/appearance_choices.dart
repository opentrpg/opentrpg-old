import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/core_l10n.dart';
import '../data/appearance_controller.dart';
import 'appearance_choice.dart';

class AppearanceModeChoice extends StatelessWidget {
  const AppearanceModeChoice({super.key, required this.selected, required this.onChanged});

  final ThemeMode selected;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return AppearanceChoice<ThemeMode>(
      key: const Key('appearance-theme'),
      selected: selected,
      onChanged: onChanged,
      options: [
        (ThemeMode.system, strings.appearanceModeSystem, AppIcons.gear, 'appearance-theme-system'),
        (ThemeMode.dark, strings.appearanceModeDark, AppIcons.moon, 'appearance-theme-dark'),
        (ThemeMode.light, strings.appearanceModeLight, AppIcons.sun, 'appearance-theme-light'),
      ],
    );
  }
}

class AppearanceTextSizeChoice extends StatelessWidget {
  const AppearanceTextSizeChoice({super.key, required this.selected, required this.onChanged});

  final TextSizePreference selected;
  final ValueChanged<TextSizePreference> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return AppearanceChoice<TextSizePreference>(
      key: const Key('appearance-text-size'),
      selected: selected,
      onChanged: onChanged,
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
    );
  }
}
