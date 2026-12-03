import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/units/measure_units.dart';
import '../../../l10n/core_l10n.dart';
import '../data/appearance_controller.dart';
import 'appearance_choice.dart';

class AppearanceUnitsSection extends ConsumerWidget {
  const AppearanceUnitsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final units = ref.watch(appearanceProvider.select((a) => a.effectiveUnits));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(strings.appearanceSectionUnits),
        AppearanceChoice<MeasureUnits>(
          key: const Key('appearance-units'),
          selected: units,
          onChanged: ref.read(appearanceProvider.notifier).selectUnits,
          options: [
            (
              MeasureUnits.metric,
              strings.appearanceUnitsMetric,
              AppIcons.compass,
              'appearance-units-metric',
            ),
            (
              MeasureUnits.imperial,
              strings.appearanceUnitsImperial,
              AppIcons.map,
              'appearance-units-imperial',
            ),
          ],
        ),
      ],
    );
  }
}
