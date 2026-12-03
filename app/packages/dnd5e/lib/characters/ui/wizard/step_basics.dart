import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import 'wizard_widgets.dart';

export 'step_class.dart';
export 'step_race.dart';
export 'wizard_widgets.dart';

const _npcValue = '__npc__';
const _noAlignment = '__none__';

class NameStep extends ConsumerStatefulWidget {
  const NameStep({super.key, required this.args});

  final WizardArgs args;

  @override
  ConsumerState<NameStep> createState() => _NameStepState();
}

class _NameStepState extends ConsumerState<NameStep> {
  late final _name = TextEditingController(
    text: ref.read(characterWizardControllerProvider(widget.args)).name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String _ownerValue(({String? userId})? owner, List<Member> players) {
    final id = owner?.userId;
    return players.any((m) => m.userId == id) ? id! : _npcValue;
  }

  @override
  Widget build(BuildContext context) {
    final args = widget.args;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final campaign = ref.watch(campaignDetailControllerProvider(args.campaignId)).value;
    final canChooseOwner = campaign?.myRole.isAtLeastDm ?? false;
    final players = [
      for (final m in campaign?.members ?? const <Member>[])
        if (m.role == CampaignRole.player) m,
    ];

    return ListView(
      key: const Key('step-name'),
      padding: stepPadding,
      children: [
        TextField(
          key: const Key('wizard-name'),
          controller: _name,
          maxLength: 100,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: context.l5e.wizardNameLabel,
            error: state.showsErrorsOf(WizardStep.name) && state.name.trim().isEmpty
                ? const SizedBox.shrink(key: Key('wizard-name-invalid'))
                : null,
          ),
          onChanged: controller.setName,
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          style: controlTextStyle(context),
          key: const Key('wizard-alignment'),
          initialValue: state.alignment ?? _noAlignment,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l5e.wizardAlignmentLabel),
          items: [
            DropdownMenuItem(value: _noAlignment, child: Text(context.l5e.wizardAlignmentNone)),
            for (final a in alignmentNames)
              DropdownMenuItem(value: a, child: Text(alignmentLabel(context.l5e, a))),
          ],
          onChanged: (value) => controller.setAlignment(value == _noAlignment ? null : value),
        ),
        if (canChooseOwner) ...[
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            style: controlTextStyle(context),
            key: const Key('wizard-owner'),
            initialValue: _ownerValue(state.owner, players),
            isExpanded: true,
            decoration: InputDecoration(labelText: context.l5e.wizardOwnerLabel),
            items: [
              DropdownMenuItem(value: _npcValue, child: Text(context.l5e.wizardOwnerNpc)),
              for (final m in players)
                DropdownMenuItem(
                  value: m.userId,
                  child: Text(m.displayName, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (value) => controller.setOwner(
              value == null || value == _npcValue ? (userId: null) : (userId: value),
            ),
          ),
        ],
      ],
    );
  }
}
