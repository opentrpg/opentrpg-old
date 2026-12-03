import 'package:material_ui/material_ui.dart';

import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/campaign_content_pack.dart';
import 'base_pack_chip.dart';
import 'translation_pack_chip.dart';

class PackTile extends StatelessWidget {
  const PackTile({
    super.key,
    required this.pack,
    required this.editable,
    required this.enabled,
    required this.requiresText,
    required this.onChanged,
  });

  final CampaignContentPack pack;
  final bool editable;
  final bool enabled;
  final String? requiresText;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final subtitle = [
      if (pack.version.isNotEmpty) l.contentPacksVersion(pack.version),
      if (pack.isBase)
        l.contentPacksAlwaysOn
      else if (!editable)
        enabled ? l.contentPacksOn : l.contentPacksOff,
      ?requiresText,
    ].join(' · ');
    final title = Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(pack.name),
        if (pack.isBase) const BasePackChip(),
        if (pack.isTranslation)
          TranslationPackChip(
            key: Key('campaign-pack-translation-${pack.id}'),
            language: pack.language,
          ),
      ],
    );
    if (!editable || pack.isBase) {
      return ListTile(
        key: Key('campaign-pack-${pack.id}'),
        leading: Icon(
          enabled ? Icons.check_circle_outline : Icons.remove_circle_outline,
          key: Key('campaign-pack-${pack.id}-${enabled ? 'on' : 'off'}'),
        ),
        title: title,
        subtitle: Text(subtitle),
        enabled: enabled,
      );
    }
    return SwitchListTile(
      key: Key('campaign-pack-${pack.id}'),
      value: enabled,
      onChanged: onChanged,
      title: title,
      subtitle: subtitle.isEmpty ? null : Text(subtitle),
    );
  }
}

class MissingRequirement extends StatelessWidget {
  const MissingRequirement({super.key, required this.packId, required this.text, this.onFix});

  final String packId;

  final String text;
  final VoidCallback? onFix;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(color: scheme.onErrorContainer)),
          ),
          if (onFix != null)
            TextButton(
              key: Key('campaign-pack-enable-required-$packId'),
              onPressed: onFix,
              child: Text(context.l10n.contentPacksEnable),
            ),
        ],
      ),
    );
  }
}

class PackSaveBar extends StatelessWidget {
  const PackSaveBar({
    super.key,
    required this.saving,
    required this.canSave,
    required this.onDiscard,
    required this.onSave,
  });

  final bool saving;
  final bool canSave;
  final VoidCallback onDiscard;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            key: const Key('campaign-packs-discard'),
            onPressed: saving ? null : onDiscard,
            child: Text(l.contentPacksDiscard),
          ),
          const SizedBox(width: 8),
          OfflineAware(
            builder: (context, canWrite) => FilledButton.icon(
              key: const Key('campaign-packs-save'),
              onPressed: canWrite && !saving && canSave ? onSave : null,
              icon: saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: Text(l.contentPacksSave),
            ),
          ),
        ],
      ),
    );
  }
}
