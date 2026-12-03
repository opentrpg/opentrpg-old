import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../data/character_wizard_controller.dart';
import 'background_picker.dart';
import 'class_skills_section.dart';
import 'languages_section.dart';
import 'step_basics.dart' show WizardLoadError, stepPadding;

export 'languages_section.dart' show srdLanguages;

class BackgroundStep extends ConsumerWidget {
  const BackgroundStep({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgrounds = ref.watch(backgroundsProvider(args.campaignId));
    return backgrounds.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => WizardLoadError(
        error: error,
        onRetry: () => ref.invalidate(backgroundsProvider(args.campaignId)),
      ),
      data: (list) => ListView(
        key: const Key('step-background'),
        padding: stepPadding,
        children: [
          BackgroundPicker(args: args, backgrounds: list),
          ClassSkillsSection(args: args),
          LanguagesSection(args: args),
        ],
      ),
    );
  }
}
