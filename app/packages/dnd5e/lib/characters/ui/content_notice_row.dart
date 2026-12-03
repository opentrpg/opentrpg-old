import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../dnd5e_characters_controller.dart';
import '../models.dart';
import 'combat/combat_errors.dart';

String contentNoticeTypeLabel(Dnd5eLocalizations l, String type) => switch (type) {
  'classes' => l.sheetContentNoticeClass,
  'subclasses' => l.sheetContentNoticeSubclass,
  'races' => l.sheetContentNoticeRace,
  'subraces' => l.sheetContentNoticeSubrace,
  'backgrounds' => l.sheetContentNoticeBackground,
  'spells' => l.sheetContentNoticeSpell,
  'creatures' => l.sheetContentNoticeCreature,
  'items' => l.sheetContentNoticeItem,
  _ => type,
};

String contentNoticeFix(Dnd5eLocalizations l, String type) => switch (type) {
  'spells' => l.sheetContentNoticeFixSpell,
  'creatures' => l.sheetContentNoticeFixCreature,
  'items' => l.sheetContentNoticeFixItem,
  _ => l.sheetContentNoticeFixSheet,
};

class ContentNoticeRow extends StatelessWidget {
  const ContentNoticeRow({super.key, required this.characterId, required this.notice});

  final String characterId;
  final InvalidChoice notice;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final color = theme.colorScheme.onErrorContainer;
    final style = theme.textTheme.bodySmall?.copyWith(color: color);
    final id = '${notice.setId}-${notice.item.index}';
    return Padding(
      key: Key('content-notice-$id'),
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${contentNoticeTypeLabel(l, notice.setId)} · ${notice.item.name}: ${notice.displayReasonOf(l)}',
                  style: style,
                ),
                if (notice.contentRemoved)
                  Text(
                    contentNoticeFix(l, notice.setId),
                    key: Key('content-notice-fix-$id'),
                    style: style?.copyWith(fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ),
          if (!notice.contentRemoved)
            OfflineAware(
              builder: (context, canWrite) => _GotItButton(
                key: Key('content-notice-ack-$id'),
                characterId: characterId,
                notice: notice,
                enabled: canWrite,
              ),
            ),
        ],
      ),
    );
  }
}

class _GotItButton extends ConsumerWidget {
  const _GotItButton({
    super.key,
    required this.characterId,
    required this.notice,
    required this.enabled,
  });

  final String characterId;
  final InvalidChoice notice;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) => TextButton(
    onPressed: enabled
        ? () => runCombat(
            context,
            () => ref
                .read(dnd5eCharacterControllerProvider(characterId).notifier)
                .acknowledgeContentNotice(notice.setId, notice.item.index),
          )
        : null,
    child: Text(context.l5e.sheetContentNoticeGotIt),
  );
}
