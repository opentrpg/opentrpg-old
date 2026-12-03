import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_terms_ref.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/sessions_controllers.dart';
import 'session_widgets.dart';
import 'summary_editor.dart';

class SummaryEditorPage extends ConsumerWidget {
  const SummaryEditorPage({super.key, required this.campaignId, required this.sessionId});

  final String campaignId;
  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final title = strings.sessionsSummaryTitle;
    final campaign = ref.watch(campaignDetailControllerProvider(campaignId));
    if (campaign.hasValue && !campaign.value!.myRole.isAtLeastDm) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text(strings.sessionsSummaryDmOnly(ref.watchGm(context, campaignId)))),
      );
    }
    final session = ref.watch(sessionControllerProvider(sessionId));
    return session.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SessionErrorView(
          error: error,
          onRetry: () => ref.invalidate(sessionControllerProvider(sessionId)),
        ),
      ),
      data: (s) => SummaryEditor(session: s),
    );
  }
}
