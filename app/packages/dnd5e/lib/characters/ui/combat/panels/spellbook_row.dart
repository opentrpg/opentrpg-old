import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/spell_category.dart';
import '../../../dnd5e_characters_controller.dart' show spellInfoKey, spellInfoProvider;
import '../../character_tabs.dart' show titleFromSpellIndex;
import 'panel_support.dart';

class SpellbookRow extends ConsumerWidget {
  const SpellbookRow({super.key, required this.panel});

  final ClassPanelContext panel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final data = panel.panel.data;
    final spellbook = panelStrings(data['spellbook']);
    final prepared = panelStrings(data['prepared']).toSet();
    final preparedMax = panelInt(data['preparedMax']);
    final info = spellbook.isEmpty
        ? null
        : ref.watch(spellInfoProvider(spellInfoKey(spellbook))).value;
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      key: const Key('wizard-spellbook'),
      tilePadding: EdgeInsets.zero,
      leading: AppIcon(AppIcons.spellbook, color: Theme.of(context).colorScheme.primary),
      title: Text(l.spellbookTitle),
      subtitle: Text(
        preparedMax == null
            ? l.spellbookPrepared(prepared.length)
            : l.spellbookPreparedOf(prepared.length, preparedMax),
        key: const Key('wizard-prepared-count'),
      ),
      children: [
        if (spellbook.isEmpty) ListTile(title: Text(l.spellbookEmpty)),
        for (final index in spellbook)
          ListTile(
            key: Key('spellbook-$index'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(
              prepared.contains(index) ? Icons.check_circle : Icons.circle_outlined,
              size: 20,
              semanticLabel: prepared.contains(index)
                  ? l.spellbookPreparedLabel
                  : l.spellbookNotPreparedLabel,
            ),
            title: Text(info?[index]?.name ?? titleFromSpellIndex(index)),
            trailing: SpellCategoryIcon(info?[index]?.category),
            subtitle: info?[index] == null
                ? null
                : Text(
                    info![index]!.level == 0
                        ? l.spellbookCantrip
                        : l.spellbookLevel(info[index]!.level),
                  ),
          ),
      ],
    );
  }
}
