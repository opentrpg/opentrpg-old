import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart' show optionTitleStyle;
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/textures.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show NameWithOriginal;

import '../../../catalog/domain/catalog_format.dart' show spellLevelLabel;
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../../ui/spell_category.dart';
import '../../models.dart';
import 'level_up_expandable_text.dart';

class LevelUpOptionCard extends StatelessWidget {
  const LevelUpOptionCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
    this.showSpellLevel = false,
  });

  final LevelUpOption option;
  final bool selected;
  final VoidCallback? onTap;
  final bool showSpellLevel;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final available = option.availableNow;
    final enabled = available && onTap != null;
    final structured = option.requirements.isNotEmpty;
    return Opacity(
      opacity: available ? 1 : 0.55,
      child: RuneCard(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        color: selected ? tokens.ember.withValues(alpha: 0.16) : null,
        borderColor: selected ? tokens.ember : null,
        onTap: enabled ? onTap : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 20,
                  color: selected ? tokens.ember : tokens.boneMuted,
                ),
                const SizedBox(width: 8),
                if (SpellCategory.fromApi(option.spellCategory) != null) ...[
                  SpellCategoryIcon(option.spellCategory),
                  const SizedBox(width: 6),
                ],
                Expanded(
                  child: NameWithOriginal(
                    option.name,
                    original: option.originalName,
                    style: optionTitleStyle(context),
                  ),
                ),
                if (showSpellLevel && option.spellLevel != null)
                  Text(
                    spellLevelLabel(l, option.spellLevel!),
                    style: theme.textTheme.labelSmall?.copyWith(color: tokens.arcane),
                  ),
                if (option.spellLevel != null)
                  DetailInfoButton(
                    key: Key('detail-spell-${option.index}'),
                    onPressed: () => openSpellDetail(context, option.index),
                  ),
                if (option.itemId != null)
                  DetailInfoButton(
                    key: Key('detail-item-${option.index}'),
                    onPressed: () => openItemDetail(context, option.itemId!),
                  ),
              ],
            ),
            if (option.cost != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(Icons.bolt, size: 14, color: tokens.arcane),
                  const SizedBox(width: 4),
                  Text(
                    l.levelUpCost(option.cost!.label),
                    key: Key('levelup-cost-${option.index}'),
                    style: theme.textTheme.bodySmall?.copyWith(color: tokens.arcane),
                  ),
                ],
              ),
            ],
            if (option.trigger != null) ...[
              const SizedBox(height: 4),
              TriggerLine(option.trigger!, key: Key('levelup-trigger-${option.index}')),
            ],
            if (structured) ...[
              const SizedBox(height: 6),
              RequirementChips(
                option.requirements,
                key: Key('levelup-requirements-${option.index}'),
                keyPrefix: 'levelup-requirement-${option.index}',
                gm: context.l5e.gameMasterShort,
              ),
            ] else if (option.prerequisitesText != null) ...[
              const SizedBox(height: 4),
              Text(
                l.levelUpPrerequisite(option.prerequisitesText!),
                key: Key('levelup-prerequisite-${option.index}'),
                style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
              ),
            ],
            if (!option.eligible && !(structured && option.requirements.any((r) => r.isUnmet))) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  AppIcon(AppIcons.chains, size: 14, color: tokens.blood),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      option.reason ?? l.levelUpRequirementsUnmet,
                      key: Key('levelup-reason-${option.index}'),
                      style: theme.textTheme.bodySmall?.copyWith(color: tokens.blood),
                    ),
                  ),
                ],
              ),
            ],
            if (option.effectsPreview.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [for (final effect in option.effectsPreview) EffectChip(effect: effect)],
              ),
            ],
            if (option.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              ExpandableText(option.description),
            ],
          ],
        ),
      ),
    );
  }
}
