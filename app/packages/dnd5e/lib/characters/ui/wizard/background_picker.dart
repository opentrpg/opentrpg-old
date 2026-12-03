import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;

import '../../../catalog/data/models.dart' show Background;
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../catalog/ui/rich_fact_row.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart' show skillLabel;
import '../level_up/level_up_widgets.dart' show ExpandableText;

const _noBackground = '__none__';

class BackgroundPicker extends ConsumerWidget {
  const BackgroundPicker({super.key, required this.args, required this.backgrounds});

  final WizardArgs args;
  final List<Background> backgrounds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final theme = Theme.of(context);
    final granted = state.backgroundSkills;
    final background = state.background;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                style: controlTextStyle(context),
                key: const Key('wizard-background'),
                initialValue: state.backgroundIndex ?? _noBackground,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.wizardBackgroundLabel),
                items: [
                  DropdownMenuItem(value: _noBackground, child: Text(l.wizardBackgroundNone)),
                  for (final b in backgrounds)
                    DropdownMenuItem(value: b.index, child: Text(b.displayName)),
                ],
                onChanged: (value) => controller.selectBackground(
                  backgrounds.where((b) => b.index == value).firstOrNull,
                ),
              ),
            ),
            const SizedBox(width: 4),
            DetailInfoButton(
              key: Key('detail-background-${background?.index ?? 'none'}'),
              onPressed: background == null
                  ? null
                  : () => openBackgroundDetail(context, background),
            ),
          ],
        ),
        if (background != null) ...[
          const SizedBox(height: 8),
          if (granted.isNotEmpty)
            Text(
              l.wizardBackgroundSkills(granted.map((s) => skillLabel(l, s)).join(', ')),
              key: const Key('wizard-background-skills'),
            ),
          if (background.startingEquipmentText != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: RichFactRow(
                l.wizardBackgroundEquipment,
                background.startingEquipmentText,
                style: theme.textTheme.bodySmall,
              ),
            ),
          if ((background.featureName ?? '').isNotEmpty || background.featureDescription.isNotEmpty)
            Padding(
              key: const Key('wizard-background-feature'),
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((background.featureName ?? '').isNotEmpty)
                    Text(background.featureName!, style: theme.textTheme.titleSmall),
                  ExpandableText(background.featureDescription),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
