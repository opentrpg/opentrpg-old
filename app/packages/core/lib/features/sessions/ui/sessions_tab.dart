import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../data/sessions_controllers.dart';
import 'sessions_calendar_view.dart';
import 'sessions_list_view.dart';
import 'session_widgets.dart';

export 'session_tile.dart';

class SessionsTab extends ConsumerStatefulWidget {
  const SessionsTab({super.key, required this.campaign});

  final CampaignDetail campaign;

  @override
  ConsumerState<SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends ConsumerState<SessionsTab> {
  bool _calendar = false;
  late DateTime _focused = ref.read(sessionsClockProvider)();
  DateTime? _selected;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final campaign = widget.campaign;
    final isDm = campaign.myRole.isAtLeastDm;
    final sessions = ref.watch(sessionsControllerProvider(campaign.id));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isDm
          ? OfflineAwareFab(
              fabKey: const Key('sessions-new'),
              onPressed: () => context.push(AppRoutes.sessionNew(campaign.id)),
              icon: const Icon(Icons.event_available_outlined),
              label: Text(strings.sessionsNew),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<bool>(
              key: const Key('sessions-view-toggle'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.view_list_outlined),
                  label: Text(strings.sessionsViewList, key: const Key('sessions-view-list')),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(
                    strings.sessionsViewCalendar,
                    key: const Key('sessions-view-calendar'),
                  ),
                ),
              ],
              selected: {_calendar},
              onSelectionChanged: (value) => setState(() => _calendar = value.first),
            ),
          ),
          Expanded(
            child: sessions.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => SessionErrorView(
                error: error,
                onRetry: () => ref.invalidate(sessionsControllerProvider(campaign.id)),
              ),
              data: (list) => RefreshIndicator(
                onRefresh: () =>
                    ref.read(sessionsControllerProvider(campaign.id).notifier).reload(),
                child: _calendar
                    ? SessionsCalendarView(
                        campaign: campaign,
                        sessions: list,
                        focused: _focused,
                        selected: _selected,
                        onSelected: (selected, focused) => setState(() {
                          _selected = selected;
                          _focused = focused;
                        }),
                        onPageChanged: (focused) => _focused = focused,
                      )
                    : SessionsListView(campaign: campaign, sessions: list),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
