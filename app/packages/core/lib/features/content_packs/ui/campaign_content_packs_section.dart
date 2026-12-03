import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../data/campaign_content_packs_controller.dart';
import '../domain/campaign_content_pack.dart';
import 'content_pack_tiles.dart';
import 'translation_pack_chip.dart';

class CampaignContentPacksSection extends ConsumerStatefulWidget {
  const CampaignContentPacksSection({super.key, required this.campaignId, required this.editable});

  final String campaignId;
  final bool editable;

  @override
  ConsumerState<CampaignContentPacksSection> createState() => _CampaignContentPacksSectionState();
}

class _CampaignContentPacksSectionState extends ConsumerState<CampaignContentPacksSection> {
  Set<String>? _draft;
  bool _saving = false;

  static Set<String> _enabledOf(List<CampaignContentPack> packs) => {
    for (final p in packs)
      if (p.enabled && !p.isBase) p.id,
  };

  void _toggle(List<CampaignContentPack> packs, String id, bool on) {
    final next = {...(_draft ?? _enabledOf(packs))};
    on ? next.add(id) : next.remove(id);
    setState(() => _draft = _sameSet(next, _enabledOf(packs)) ? null : next);
  }

  void _enableAlso(List<CampaignContentPack> packs, Iterable<String> ids) {
    final next = {...(_draft ?? _enabledOf(packs)), ...ids};
    setState(() => _draft = _sameSet(next, _enabledOf(packs)) ? null : next);
  }

  static bool _sameSet(Set<String> a, Set<String> b) => a.length == b.length && a.containsAll(b);

  Future<void> _save() async {
    final draft = _draft;
    if (draft == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final gm = ref.readGm(context, widget.campaignId);
    setState(() => _saving = true);
    try {
      await ref
          .read(campaignContentPacksControllerProvider(widget.campaignId).notifier)
          .save(draft);
      if (!mounted) return;
      setState(() => _draft = null);
      showAppMessageWith(messenger, context.l10n.contentPacksSaved);
    } catch (error) {
      showAppMessageWith(messenger, describeContentPacksError(error, gm: gm));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final value = ref.watch(campaignContentPacksControllerProvider(widget.campaignId));
    return Card(
      key: const Key('campaign-packs'),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                widget.editable ? l.contentPacksTitleEditable : l.contentPacksTitle,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                widget.editable
                    ? l.contentPacksIntroEditable
                    : l.contentPacksIntro(ref.watchGm(context, widget.campaignId)),
                style: theme.textTheme.bodySmall,
              ),
            ),
            value.when(
              skipLoadingOnReload: true,
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(describeApiError(error), key: const Key('campaign-packs-error')),
                    TextButton.icon(
                      onPressed: () =>
                          ref.invalidate(campaignContentPacksControllerProvider(widget.campaignId)),
                      icon: const Icon(Icons.refresh),
                      label: Text(l.contentPacksRetry),
                    ),
                  ],
                ),
              ),
              data: _list,
            ),
            if (widget.editable)
              ?ref
                  .watch(campaignSystemUiProvider(widget.campaignId))
                  .campaignRulesSection(widget.campaignId),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton.icon(
                key: const Key('campaign-packs-compendium'),
                onPressed: () => context.push(AppRoutes.campaignCompendium(widget.campaignId)),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(l.contentPacksCompendium),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _list(List<CampaignContentPack> packs) {
    final theme = Theme.of(context);
    final l = context.l10n;
    final names = {for (final p in packs) p.id: p.name};
    final enabled = _draft ?? _enabledOf(packs);
    final missing = missingPackRequirements(packs, enabled);
    final imported = packs.where((p) => !p.isBase).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final pack in campaignPacksInOrder(packs))
          PackTile(
            pack: pack,
            editable: widget.editable && !_saving,
            enabled: pack.isBase || enabled.contains(pack.id),
            requiresText: pack.isTranslation
                ? l.contentPacksTranslates(packNamesOf(pack.translates, names))
                : pack.requires.isEmpty
                ? null
                : l.contentPacksRequires(packNamesOf(pack.requires, names)),
            onChanged: (on) => _toggle(packs, pack.id, on),
          ),
        if (imported.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              l.contentPacksEmpty,
              key: const Key('campaign-packs-empty'),
              style: theme.textTheme.bodySmall,
            ),
          ),
        for (final entry in missing.entries)
          MissingRequirement(
            key: Key('campaign-pack-missing-${entry.key}'),
            packId: entry.key,
            text: l.contentPacksMissing(
              l.contentPacksQuoted(names[entry.key] ?? entry.key),
              entry.value.map((r) => l.contentPacksQuoted(names[r] ?? r)).join(', '),
            ),
            onFix: widget.editable && entry.value.every(names.containsKey)
                ? () => _enableAlso(packs, entry.value)
                : null,
          ),
        if (widget.editable && _draft != null)
          PackSaveBar(
            saving: _saving,
            canSave: missing.isEmpty,
            onDiscard: () => setState(() => _draft = null),
            onSave: _save,
          ),
      ],
    );
  }
}
