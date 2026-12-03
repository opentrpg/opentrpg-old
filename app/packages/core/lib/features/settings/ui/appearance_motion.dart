import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/motion/motion_settings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../l10n/core_l10n.dart';
import 'appearance_choice.dart';

class AppearanceMotionSection extends ConsumerWidget {
  const AppearanceMotionSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final motion = ref.watch(motionSettingsProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
          child: Text(strings.appearanceMotionHint, style: Theme.of(context).textTheme.bodySmall),
        ),
      ],
    );
  }
}
