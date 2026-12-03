import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/systems/system_registry.dart';
import '../../../../core/ui/adaptive_scaffold.dart';
import '../../../campaigns/data/campaigns_controller.dart';
import '../../../characters/data/characters_controller.dart';
import '../../../items/data/items_controllers.dart';
import '../../../sessions/ui/next_session_card.dart';
import '../../data/session_controllers.dart';
import '../stash_card.dart';
import 'dm_pending_approvals_card.dart';
import 'dm_rolls_card.dart';
import 'dm_sent_card.dart';
import 'dm_shops_card.dart';

class DmSessionPage extends ConsumerStatefulWidget {
  const DmSessionPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<DmSessionPage> createState() => _DmSessionPageState();
}

class _DmSessionPageState extends ConsumerState<DmSessionPage> {
  String get _campaignId => widget.campaignId;

  @override
  Widget build(BuildContext context) {
    final campaign = ref.watch(campaignDetailControllerProvider(_campaignId)).value;
    if (campaign == null) return const Center(child: CircularProgressIndicator());
    final system = ref.watch(campaignSystemUiProvider(_campaignId));
    final characters = ref.watch(system.tableCharacters(_campaignId));

    Future<void> refresh() async {
      for (final provider in system.tableProviders(_campaignId)) {
        ref.invalidate(provider);
      }
      ref.invalidate(restRequestsControllerProvider(_campaignId));
      ref.invalidate(changeRequestsControllerProvider);
      ref.invalidate(stashControllerProvider(_campaignId));
      ref.invalidate(shopsControllerProvider(_campaignId));
      ref.invalidate(messagesControllerProvider(_campaignId));
    }

    final pending = DmPendingApprovalsCard(campaignId: _campaignId);
    List<Widget> rest({EdgeInsetsGeometry? nextSessionMargin}) => [
      DmSentCard(campaignId: _campaignId),
      DmRollsCard(campaignId: _campaignId),
      PartyStashCard(campaign: campaign, characters: characters),
      if (system.usesMoney) DmShopsCard(campaign: campaign),
      NextSessionCard(showAction: false, margin: nextSessionMargin),
    ];

    if (AdaptiveBreakpoints.usesTwoPanes(context)) {
      Widget column(Key key, List<Widget> children) => RefreshIndicator(
        onRefresh: refresh,
        child: ListView(
          key: key,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: children,
        ),
      );
      return KeyedSubtree(
        key: const Key('dm-session'),
        child: system.partyPanel(
          context,
          _campaignId,
          columns: (roster, actions) => Row(
            key: const Key('dm-session-columns'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: column(const Key('dm-column-left'), [pending, roster])),
              Expanded(
                child: column(const Key('dm-column-right'), [
                  actions,
                  const SizedBox(height: 8),
                  ...rest(nextSessionMargin: const EdgeInsets.only(top: 8)),
                ]),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: ListView(
        key: const Key('dm-session'),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
        children: [
          pending,
          system.partyPanel(context, _campaignId),
          const SizedBox(height: 8),
          ...rest(),
        ],
      ),
    );
  }
}
