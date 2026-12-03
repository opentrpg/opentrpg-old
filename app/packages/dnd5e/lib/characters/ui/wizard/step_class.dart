import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/domain/catalog_format.dart';
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/class_theme.dart';
import '../level_up/hp_mode_chooser.dart';
import 'wizard_widgets.dart';

class ClassStep extends ConsumerWidget {
  const ClassStep({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final classes = ref.watch(classesProvider(args.campaignId));

    return classes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => WizardLoadError(
        error: error,
        onRetry: () => ref.invalidate(classesProvider(args.campaignId)),
      ),
      data: (list) => ListView(
        key: const Key('step-class'),
        padding: stepPadding,
        children: [
          Text(l.wizardClassStartLevel, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 4),
          for (final c in list.where((c) => !c.auxiliary))
            WizardChoiceCard(
              key: Key('class-${c.index}'),
              selected: c.index == state.classIndex,
              accent: classAccentOf(context, c.index),
              leading: AppIcon(
                classThemeOf(c.index).icon,
                size: 28,
                color: classAccentOf(context, c.index),
              ),
              title: c.displayName,
              lines: [
                if (c.hitDie != null) l.wizardClassHitDie(c.hitDie!),
                if (c.isSpellcaster)
                  c.spellcastingAbility == null
                      ? l.wizardClassCasts
                      : l.wizardClassCastsWith(abilityLabel(l, c.spellcastingAbility!))
                else
                  l.wizardClassNoCast,
              ],
              onTap: () => controller.selectClass(c.index),
              infoKey: Key('detail-class-${c.index}'),
              onInfo: () => openClassDetail(context, c.index),
            ),
          if (state.classIndex != null) ...[
            const SizedBox(height: 8),
            if (state.classDetail == null && state.loadError == null)
              const Center(child: CircularProgressIndicator())
            else if (state.classDetail == null)
              WizardInlineError(
                message: state.loadError!,
                onRetry: () => controller.selectClass(state.classIndex!),
              )
            else
              WizardClassSummary(state: state, controller: controller),
          ],
          if (state.hitPointModes.length > 1) ...[
            const SizedBox(height: 16),
            Text(l.wizardHpModeTitle, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            HpModeChooser(
              keyPrefix: 'wizard-hp-mode',
              modes: state.hitPointModes,
              selected: state.hpMode,
              onSelected: controller.setHpMode,
            ),
          ],
        ],
      ),
    );
  }
}

class WizardClassSummary extends StatelessWidget {
  const WizardClassSummary({super.key, required this.state, required this.controller});

  final WizardState state;
  final CharacterWizardController controller;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final detail = state.classDetail!;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (detail.savingThrows.isNotEmpty)
          Text(l.wizardClassSaves(detail.savingThrows.map((a) => abilityLabel(l, a)).join(', '))),
        if (detail.skillChoices.choose > 0) Text(l.wizardClassSkills(detail.skillChoices.choose)),
        if (state.needsSubclass) ...[
          const SizedBox(height: 12),
          Text(
            detail.subclassFlavor == null || detail.subclassFlavor!.isEmpty
                ? l.wizardSubclass
                : detail.subclassFlavor!,
            key: const Key('wizard-subclass-title'),
            style: theme.textTheme.titleSmall?.copyWith(
              color: state.showsErrorsOf(WizardStep.classChoice) && state.subclassIndex == null
                  ? theme.colorScheme.error
                  : null,
            ),
          ),
          const SizedBox(height: 4),
          for (final sub in detail.subclasses)
            WizardChoiceCard(
              key: Key('subclass-${sub.index}'),
              source: sub.source,
              selected: sub.index == state.subclassIndex,
              title: sub.displayName,
              lines: [if (sub.flavor != null) sub.flavor!],
              onTap: () => controller.selectSubclass(sub.index),
              infoKey: Key('detail-subclass-${sub.index}'),
              onInfo: () => openClassDetail(context, detail.index),
            ),
        ],
      ],
    );
  }
}
