import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/characters/change_detail.dart';
import '../../../../core/characters/models.dart';
import '../../../../core/motion/rest_celebration.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/systems/system_registry.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/reserved_gold.dart';
import '../../../../core/theme/textures.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';
import '../../../../core/ui/adaptive_scaffold.dart';
import '../../../../core/ui/arrow_text.dart';
import '../../../../core/ui/offline_widgets.dart';
import '../../../activity/roll_history.dart';
import '../../../campaigns/data/campaigns_controller.dart';
import '../../../campaigns/domain/campaign_models.dart';
import '../../../characters/data/characters_controller.dart';
import '../../../items/data/items_controllers.dart';
import '../../../items/data/models.dart' show ShopSummary;
import '../../../sessions/ui/next_session_card.dart';
import '../../data/session_controllers.dart';
import '../session_feedback.dart';
import '../stash_card.dart';

/// "Mesa del DM", from top to bottom: "Por aprobar" (rest requests and change
/// requests, only when there are any), the party panel of the game system
/// (D&D 5e: the party at a glance, then the party actions), the party stash,
/// the shops with their open/closed switch and the next session. For DMs and
/// the Owner. From 1200 dp, in two columns.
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
    }

    final pending = _PendingApprovalsCard(campaignId: _campaignId);
    List<Widget> rest({EdgeInsetsGeometry? nextSessionMargin}) => [
      _RollHistoryCard(campaignId: _campaignId),
      PartyStashCard(campaign: campaign, characters: characters),
      _ShopsCard(campaign: campaign),
      NextSessionCard(showAction: false, margin: nextSessionMargin),
    ];

    // From 1200 dp (the desktop, a tablet in landscape) the same table in two
    // columns: what waits and the party on the left; the party actions, the
    // loot and the shops on the right.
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
                  // The column has its side padding: the card lines up with
                  // the others instead of adding 16 more on each side.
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

/// "Tiradas": the last dice rolled from the sheets of the characters, live;
/// "Ver todas" opens the whole history.
class _RollHistoryCard extends StatelessWidget {
  const _RollHistoryCard({required this.campaignId});

  final String campaignId;

  static const _latest = 5;

  void _openAll(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Historial de tiradas', style: Theme.of(context).textTheme.titleLarge),
          ),
          Expanded(child: RollHistoryList(campaignId: campaignId)),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ParchmentCard(
      key: const Key('dm-rolls'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.rune, color: context.tokens.boneMuted),
              const SizedBox(width: 8),
              Expanded(child: Text('Tiradas', style: theme.textTheme.titleMedium)),
              TextButton(
                key: const Key('dm-rolls-all'),
                onPressed: () => _openAll(context),
                child: const Text('Ver todas'),
              ),
            ],
          ),
          RollHistoryList(campaignId: campaignId, limit: _latest, shrinkWrap: true),
        ],
      ),
    );
  }
}

/// Shops of the campaign with their open/closed switch.
class _ShopsCard extends ConsumerWidget {
  const _ShopsCard({required this.campaign});

  final CampaignDetail campaign;

  Future<void> _toggle(BuildContext context, WidgetRef ref, ShopSummary shop, bool open) =>
      runTableAction(
        context,
        () => ref.read(shopsControllerProvider(campaign.id).notifier).setOpen(shop.id, open),
        success: open ? '${shop.name} está abierta.' : '${shop.name} está cerrada.',
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final shops = ref.watch(shopsControllerProvider(campaign.id));
    return ParchmentCard(
      key: const Key('dm-shops'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIcon(AppIcons.coins, color: context.tokens.boneMuted),
              const SizedBox(width: 8),
              Expanded(child: Text('Tiendas', style: theme.textTheme.titleMedium)),
            ],
          ),
          shops.when(
            skipLoadingOnReload: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => TextButton(
              onPressed: () => ref.invalidate(shopsControllerProvider(campaign.id)),
              child: const Text('No se pudieron cargar las tiendas. Reintentar'),
            ),
            data: (list) => list.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Text('Aún no hay tiendas en esta campaña.'),
                  )
                : Column(
                    children: [
                      for (final shop in list)
                        OfflineAware(
                          builder: (context, canWrite) => SwitchListTile(
                            key: Key('dm-shop-${shop.id}'),
                            contentPadding: EdgeInsets.zero,
                            title: Text(shop.name),
                            subtitle: Text(shop.isOpen ? 'Abierta' : 'Cerrada'),
                            value: shop.isOpen,
                            onChanged: canWrite
                                ? (open) => _toggle(context, ref, shop, open)
                                : null,
                            secondary: IconButton(
                              key: Key('dm-shop-open-${shop.id}'),
                              tooltip: 'Abrir tienda',
                              onPressed: () => context.push(AppRoutes.shop(campaign.id, shop.id)),
                              icon: const AppIcon(AppIcons.treasure),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// "Por aprobar": what waits for the DM, at the top of the table and only when
/// there is something. The first [_shown] rest requests and change requests,
/// each with its summary, "Revisar" and "Aprobar" (the only filled button of
/// its row), "Ver todas (N)" with the total to unfold the rest, and "Ver
/// solicitudes de cambio (N)" to their full list (with history). The only
/// surface of the table with a golden hairline and title: the gold marks
/// what waits for a decision. Approving a rest plays its campfire or moon.
class _PendingApprovalsCard extends ConsumerWidget {
  const _PendingApprovalsCard({required this.campaignId});

  final String campaignId;

  static const _shown = 3;

  ChangeRequestsKey get _pendingKey =>
      (campaignId: campaignId, status: ChangeRequestStatus.pending);

  Future<void> _approveRest(BuildContext context, WidgetRef ref, RestRequest request) async {
    final done = await runTableAction(
      context,
      () => ref.read(restRequestsControllerProvider(campaignId).notifier).approve(request),
      success: 'Descanso aprobado para ${request.characterName}.',
    );
    if (done && context.mounted) showRestCelebration(context, request.kind);
  }

  Future<void> _rejectRest(BuildContext context, WidgetRef ref, RestRequest request) =>
      runTableAction(
        context,
        () => ref.read(restRequestsControllerProvider(campaignId).notifier).reject(request),
        success: 'Descanso rechazado para ${request.characterName}.',
      );

  /// The detail of a rest request, to approve or reject it.
  Future<void> _reviewRest(BuildContext context, WidgetRef ref, RestRequest request) async {
    final approve = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: Key('rest-review-dialog-${request.id}'),
        title: Text(request.characterName),
        content: Text(request.description),
        actions: [
          TextButton(
            key: Key('rest-reject-${request.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Rechazar'),
          ),
          FilledButton(
            key: Key('rest-review-approve-${request.id}'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Aprobar'),
          ),
        ],
      ),
    );
    if (approve == null || !context.mounted) return;
    approve ? await _approveRest(context, ref, request) : await _rejectRest(context, ref, request);
  }

  Future<void> _approveChange(BuildContext context, WidgetRef ref, ChangeRequest request) =>
      runTableAction(context, () async {
        try {
          await ref
              .read(changeRequestsControllerProvider(_pendingKey).notifier)
              .approve(request.id);
        } catch (_) {
          // Somebody else may have resolved it: the list shows what is left.
          ref.invalidate(changeRequestsControllerProvider);
          rethrow;
        }
      }, success: 'Solicitud aprobada.');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rests = ref.watch(restRequestsControllerProvider(campaignId)).value ?? const [];
    final changes = ref.watch(changeRequestsControllerProvider(_pendingKey)).value ?? const [];
    final total = rests.length + changes.length;
    if (total == 0) return const SizedBox.shrink();
    final system = ref.watch(campaignSystemUiProvider(campaignId));
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final rows = <Widget>[
      for (final request in rests)
        _PendingRow(
          key: Key('rest-petition-${request.id}'),
          icon: request.kind == RestKind.short ? AppIcons.campfire : AppIcons.moon,
          title: request.characterName,
          summary: [
            request.description,
            if (request.requestedAt case final at?) describeDataAge(at.toLocal(), DateTime.now()),
          ].join(' · '),
          reviewKey: Key('rest-review-${request.id}'),
          approveKey: Key('rest-approve-${request.id}'),
          onReview: () => _reviewRest(context, ref, request),
          onApprove: () => _approveRest(context, ref, request),
        ),
      for (final request in changes)
        _PendingRow(
          key: Key('pending-change-${request.id}'),
          icon: AppIcons.quill,
          title: [
            if (request.characterName.isNotEmpty) request.characterName,
            request.type.label,
          ].join(' · '),
          summary: changeSummary(
            system.describeChangeRequest(request) ??
                describeCoreChange(request) ??
                PlainChangeDetail(genericPayloadLines(request.payload)),
            type: request.type,
            formatMoney: system.formatMoney,
          ),
          reviewKey: Key('pending-review-${request.id}'),
          approveKey: Key('pending-approve-${request.id}'),
          onReview: () => context.push(AppRoutes.changeRequests(campaignId)),
          onApprove: () => _approveChange(context, ref, request),
        ),
    ];

    return ReservedGold(
      reason: GoldReason.pending,
      child: RuneCard(
        key: const Key('dm-pending'),
        borderColor: tokens.oldGold,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Por aprobar',
                      key: const Key('dm-pending-title'),
                      style: theme.textTheme.titleMedium?.copyWith(color: tokens.oldGoldText),
                    ),
                  ),
                  Text(
                    '$total',
                    key: const Key('dm-pending-count'),
                    style: theme.textTheme.titleMedium
                        ?.merge(AppTypography.numeric)
                        .copyWith(color: tokens.oldGoldText),
                  ),
                ],
              ),
            ),
            _PendingRows(rows: rows, shown: _shown),
            if (changes.isNotEmpty)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton(
                  key: const Key('dm-change-requests'),
                  style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
                  onPressed: () => context.push(AppRoutes.changeRequests(campaignId)),
                  child: Text('Ver solicitudes de cambio (${changes.length})'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The rows of [_PendingApprovalsCard]: the first [shown], and "Ver todas
/// (N)" with the total (rests and changes) to unfold the rest in place.
class _PendingRows extends StatefulWidget {
  const _PendingRows({required this.rows, required this.shown});

  final List<Widget> rows;
  final int shown;

  @override
  State<_PendingRows> createState() => _PendingRowsState();
}

class _PendingRowsState extends State<_PendingRows> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    final more = rows.length > widget.shown;
    final visible = _all || !more ? rows : rows.take(widget.shown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, row) in visible.indexed) ...[if (i > 0) const Divider(height: 1), row],
        if (more)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('dm-pending-all'),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? 'Ver menos' : 'Ver todas (${rows.length})'),
            ),
          ),
      ],
    );
  }
}

/// One request of [_PendingApprovalsCard]: who and what, then "Revisar" and
/// "Aprobar" on their own line so the summary is never squeezed.
class _PendingRow extends StatelessWidget {
  const _PendingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.summary,
    required this.reviewKey,
    required this.approveKey,
    required this.onReview,
    required this.onApprove,
  });

  final AppIcons icon;
  final String title;
  final String summary;
  final Key reviewKey;
  final Key approveKey;
  final VoidCallback onReview;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AppIcon(icon, size: 22, color: context.tokens.boneMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    ArrowText(summary, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              TextButton(key: reviewKey, onPressed: onReview, child: const Text('Revisar')),
              OfflineAware(
                // Tonal: several rows stack here, and the gold frame of the
                // section already says a decision is waiting.
                builder: (context, canWrite) => FilledButton.tonal(
                  key: approveKey,
                  style: tonalButtonStyle(context),
                  onPressed: canWrite ? onApprove : null,
                  child: const Text('Aprobar'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
