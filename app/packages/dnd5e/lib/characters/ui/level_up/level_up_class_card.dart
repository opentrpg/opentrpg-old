import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/textures.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/arrow_text.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/class_theme.dart';
import '../../models.dart';

class LevelUpClassCard extends ConsumerWidget {
  const LevelUpClassCard({
    super.key,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final LevelUpClassOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final classTheme = classThemeOf(option.classIndex);
    final accent = classAccent(context, ref, option.classIndex);
    final name = classThemes[option.classIndex]?.labelEs ?? option.name;
    final levels = option.auxiliary
        ? l.levelUpClassAuxiliary
        : option.isNew
        ? l.levelUpClassNew
        : l.levelUpClassLevels(option.currentLevel, option.currentLevel + 1);
    return Opacity(
      opacity: option.allowed ? 1 : 0.55,
      child: RuneCard(
        key: Key('levelup-class-${option.classIndex}'),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.all(12),
        color: selected ? tokens.ember.withValues(alpha: 0.16) : null,
        borderColor: selected ? tokens.ember : null,
        onTap: option.allowed ? onTap : null,
        child: Row(
          children: [
            AppIcon(classTheme.icon, size: 32, color: accent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: optionTitleStyle(context)),
                  ArrowText('$levels · d${option.hitDie}', style: theme.textTheme.bodySmall),
                  if (option.prerequisitesText case final prerequisites?)
                    Text(
                      l.levelUpClassPrerequisites(prerequisites),
                      key: Key('levelup-class-prerequisites-${option.classIndex}'),
                      style: theme.textTheme.bodySmall,
                    ),
                  if (!option.allowed && option.reason != null)
                    Text(
                      option.reason!,
                      key: Key('levelup-class-reason-${option.classIndex}'),
                      style: theme.textTheme.bodySmall?.copyWith(color: tokens.blood),
                    ),
                ],
              ),
            ),
            if (selected) Icon(Icons.check_circle, color: tokens.ember),
          ],
        ),
      ),
    );
  }
}
