import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/lore_controllers.dart';
import 'lore_editor_form.dart';

class LoreEditorPage extends ConsumerWidget {
  const LoreEditorPage({super.key, required this.campaignId, this.entryId, this.initialParentId});

  final String campaignId;
  final String? entryId;
  final String? initialParentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final title = entryId == null ? l10n.loreEditorNewTitle : l10n.loreEditorEditTitle;
    final campaign = ref.watch(campaignDetailControllerProvider(campaignId));
    if (campaign.hasValue && !campaign.value!.myRole.isAtLeastDm) {
      return Scaffold(
        appBar: AppBar(title: Text(title)),
        body: Center(child: Text(l10n.loreEditorDmOnly(ref.watchGm(context, campaignId)))),
      );
    }
    if (entryId == null) {
      return LoreEditorForm(campaignId: campaignId, initialParentId: initialParentId);
    }
    final entry = ref.watch(loreEntryControllerProvider(entryId!));
    return entry.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: Text(title)),
        body: ContentErrorView(
          error: error,
          onRetry: () => ref.invalidate(loreEntryControllerProvider(entryId!)),
        ),
      ),
      data: (entry) => LoreEditorForm(campaignId: campaignId, entry: entry),
    );
  }
}
