import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../dnd5e_characters_controller.dart';
import '../models.dart';
import 'invalid_choice_replacement.dart';
import 'invalid_choices_actions.dart';

class InvalidChoicesPage extends ConsumerStatefulWidget {
  const InvalidChoicesPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<InvalidChoicesPage> createState() => _InvalidChoicesPageState();
}

class _InvalidChoicesPageState extends ConsumerState<InvalidChoicesPage>
    with InvalidChoicesActions {
  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final detail = ref.watch(characterControllerProvider(widget.characterId));
    final planAsync = ref.watch(invalidChoicesProvider(widget.characterId));
    final pending = detail.value?.invalidChoices.isNotEmpty ?? false;

    return PopScope(
      canPop: !pending || (!busy && planAsync.hasError),
      child: Scaffold(
        key: const Key('invalid-choices'),
        appBar: AppBar(title: Text(l.invalidChoicesTitle), automaticallyImplyLeading: !pending),
        body: planAsync.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(describeCharacterError(error), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => ref.invalidate(invalidChoicesProvider(widget.characterId)),
                    icon: const Icon(Icons.refresh),
                    label: Text(l.invalidChoicesRetry),
                  ),
                ],
              ),
            ),
          ),
          data: _body,
        ),
      ),
    );
  }

  String _introKind(InvalidChoices plan) {
    if (plan.invalid.isNotEmpty && plan.invalid.every((i) => i.packDisabled)) return 'packAll';
    if (plan.invalid.any((i) => i.contentUpdated)) return 'content';
    if (plan.invalid.isNotEmpty && plan.invalid.every((i) => i.linkedChanged)) return 'linked';
    return plan.invalid.any((i) => i.packDisabled) ? 'packSome' : 'changed';
  }

  Widget _body(InvalidChoices plan) {
    final l = context.l5e;
    final complete = plan.choices.every(answered);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Text(
                l.invalidChoicesIntro(_introKind(plan)),
                key: const Key('invalid-choices-intro'),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              for (final choice in plan.choices)
                InvalidChoiceReplacement(
                  choice: choice,
                  reason: plan.invalid
                      .where((i) => i.replaceKey == choice.key)
                      .firstOrNull
                      ?.displayReasonOf(l),
                  picked: picked[choice.key],
                  ability: abilities[choice.key],
                  onPick: (index) => toggle(choice, index),
                  onAbility: (key) => setState(() => abilities[choice.key] = key),
                ),
            ],
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                error!,
                key: const Key('invalid-choices-error'),
                style: TextStyle(color: context.tokens.blood),
              ),
            ),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: OfflineAware(
                builder: (context, canWrite) => FilledButton.icon(
                  key: const Key('invalid-choices-confirm'),
                  onPressed: canWrite && complete && !busy ? () => confirm(plan) : null,
                  icon: busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(l.invalidChoicesConfirm),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
