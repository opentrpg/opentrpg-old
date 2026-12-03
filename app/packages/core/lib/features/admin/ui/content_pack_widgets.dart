import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../l10n/core_l10n.dart';
import '../../content_packs/ui/base_pack_chip.dart';
import '../../content_packs/ui/translation_pack_chip.dart';
import '../../sessions/domain/session_dates.dart';
import '../domain/content_pack.dart';

class ContentPackTile extends ConsumerWidget {
  const ContentPackTile({
    super.key,
    required this.pack,
    required this.onDelete,
    this.names = const {},
  });

  final ContentPack pack;
  final Map<String, String> names;
  final ValueChanged<ContentPack> onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final imported = pack.importedAt;
    final released = pack.releasedOn;
    final strings = context.l10n;
    final locale = Localizations.localeOf(context);
    final details = [
      if (pack.systemId.isNotEmpty) strings.adminContentSystem(pack.systemId),
      strings.adminContentVersion(pack.version),
      if (pack.edition case final edition?) strings.adminContentEdition(edition),
      if (released != null) strings.adminContentReleasedOn(formatNumericDate(released, locale)),
      pack.formatVersion > 0
          ? strings.adminContentFormat(pack.formatVersion)
          : strings.adminContentBuiltIn,
      if (imported != null)
        strings.adminContentImportedOn(formatNumericDate(imported.toLocal(), locale)),
    ].join(' · ');
    final system = pack.systemId.isEmpty
        ? ref.watch(defaultGameSystemUiProvider)
        : ref.watch(gameSystemUiProvider(pack.systemId));
    final counts = contentPackCountsSummary(pack.counts, system, strings);
    final requires = pack.isTranslation
        ? strings.contentPacksTranslates(packNamesOf(pack.translates, names))
        : pack.requires.isEmpty
        ? null
        : strings.adminContentRequires(pack.requires.join(', '));
    final lines = [details, ?requires, if (counts.isNotEmpty) counts];
    return ListTile(
      key: Key('content-pack-${pack.id}'),
      leading: Icon(
        pack.isBase
            ? Icons.verified_outlined
            : pack.isTranslation
            ? Icons.translate
            : Icons.inventory_2_outlined,
      ),
      title: Wrap(
        spacing: 8,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(pack.name),
          if (pack.isBase) BasePackChip(key: Key('content-base-${pack.id}')),
          if (pack.isTranslation)
            TranslationPackChip(
              key: Key('content-translation-${pack.id}'),
              language: pack.language,
            ),
        ],
      ),
      subtitle: Text(lines.join('\n')),
      isThreeLine: lines.length > 1,
      trailing: pack.isBase
          ? null
          : IconButton(
              key: Key('content-delete-${pack.id}'),
              icon: const Icon(Icons.delete_outline),
              tooltip: context.l10n.adminContentDeleteTitle,
              onPressed: () => onDelete(pack),
            ),
    );
  }
}

class ContentImportErrorsDialog extends StatelessWidget {
  const ContentImportErrorsDialog({super.key, required this.errors, this.detail});

  final List<String> errors;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('content-import-errors'),
      title: Text(context.l10n.adminContentInvalidTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            if (detail != null)
              Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(detail!)),
            for (final error in errors)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• '),
                    Expanded(child: SelectableText(error)),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const Key('content-import-errors-close'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(context.l10n.adminContentClose),
        ),
      ],
    );
  }
}
