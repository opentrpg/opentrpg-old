import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../data/sessions_controllers.dart';
import '../domain/journal_entries.dart';
import 'journal_entry_tile.dart';
import 'journal_jump_dialog.dart';
import 'session_widgets.dart';

class JournalTab extends ConsumerStatefulWidget {
  const JournalTab({super.key, required this.campaign});

  final CampaignDetail campaign;

  @override
  ConsumerState<JournalTab> createState() => _JournalTabState();
}

class _JournalTabState extends ConsumerState<JournalTab> {
  final _search = TextEditingController();
  final _expanded = <String>{};
  final _keys = <String, GlobalKey>{};
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _jump(List<JournalEntry> all) async {
    final number = await askJournalSession(context);
    if (number == null || !mounted) return;
    final entry = all.where((e) => e.number == number).firstOrNull;
    if (entry == null) {
      showAppMessage(context, context.l10n.sessionsJournalJumpMissing(number));
      return;
    }
    setState(() {
      if (filterJournal([entry], _query).isEmpty) {
        _search.clear();
        _query = '';
      }
      _expanded.add(entry.id);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[entry.id]?.currentContext;
      if (target != null && target.mounted) Scrollable.ensureVisible(target);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final campaign = widget.campaign;
    final isDm = campaign.myRole.isAtLeastDm;
    final journal = ref.watch(journalControllerProvider(campaign.id));
    final dmSessions = isDm ? ref.watch(sessionsControllerProvider(campaign.id)).value : null;
    final now = ref.watch(sessionsClockProvider)();

    return journal.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => SessionErrorView(
        error: error,
        onRetry: () => ref.invalidate(journalControllerProvider(campaign.id)),
      ),
      data: (summaries) {
        final all = buildJournalEntries(summaries, dmSessions: dmSessions, now: now);
        final entries = filterJournal(all, _query);
        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(journalControllerProvider(campaign.id));
            ref.invalidate(sessionsControllerProvider(campaign.id));
            await ref.read(journalControllerProvider(campaign.id).future);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('journal-search'),
                          controller: _search,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: strings.sessionsJournalSearch,
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          onChanged: (value) => setState(() => _query = value),
                        ),
                      ),
                      if (all.length > 1)
                        IconButton(
                          key: const Key('journal-jump'),
                          tooltip: strings.sessionsJournalJump,
                          onPressed: () => _jump(all),
                          icon: const Icon(Icons.tag),
                        ),
                    ],
                  ),
                ),
                if (all.isEmpty)
                  Padding(
                    key: const Key('journal-empty'),
                    padding: const EdgeInsets.all(24),
                    child: Text(strings.sessionsJournalEmpty),
                  )
                else if (entries.isEmpty)
                  Padding(
                    key: const Key('journal-no-results'),
                    padding: const EdgeInsets.all(24),
                    child: Text(strings.sessionsJournalNoResults),
                  )
                else
                  for (final entry in entries)
                    KeyedSubtree(
                      key: _keys.putIfAbsent(entry.id, GlobalKey.new),
                      child: JournalEntryTile(
                        campaignId: campaign.id,
                        entry: entry,
                        isDm: isDm,
                        expanded: _expanded.contains(entry.id),
                        onToggle: () => setState(
                          () => _expanded.contains(entry.id)
                              ? _expanded.remove(entry.id)
                              : _expanded.add(entry.id),
                        ),
                      ),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }
}
