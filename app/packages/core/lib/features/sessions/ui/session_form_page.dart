import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_terms_ref.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/sessions_controllers.dart';
import 'session_form.dart';
import 'session_widgets.dart';

class SessionFormPage extends ConsumerWidget {
  const SessionFormPage({super.key, required this.campaignId, this.sessionId});

  final String campaignId;
  final String? sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final title = sessionId == null ? strings.sessionsNew : strings.sessionsEditTitle;
    final campaign = ref.watch(campaignDetailControllerProvider(campaignId));

    Widget shell(Widget body) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );

    if (campaign.hasValue && !campaign.value!.myRole.isAtLeastDm) {
      return shell(
        Center(child: Text(strings.sessionsFormDmOnly(ref.watchGm(context, campaignId)))),
      );
    }
    if (campaign.isLoading && !campaign.hasValue) {
      return shell(const Center(child: CircularProgressIndicator()));
    }
    if (campaign.hasError && !campaign.hasValue) {
      return shell(Center(child: Text(describeSessionError(campaign.error!))));
    }
    final zoneId = campaign.requireValue.timeZoneId;
    if (sessionId == null) return SessionForm(campaignId: campaignId, timeZoneId: zoneId);

    final session = ref.watch(sessionControllerProvider(sessionId!));
    return session.when(
      loading: () => shell(const Center(child: CircularProgressIndicator())),
      error: (error, _) => shell(
        SessionErrorView(
          error: error,
          onRetry: () => ref.invalidate(sessionControllerProvider(sessionId!)),
        ),
      ),
      data: (s) => SessionForm(campaignId: campaignId, timeZoneId: s.timeZoneId, session: s),
    );
  }
}
