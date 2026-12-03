import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../l10n/core_l10n.dart';

class AppearancePaletteGrid extends StatelessWidget {
  const AppearancePaletteGrid({
    super.key,
    required this.selected,
    required this.brightness,
    required this.onChanged,
  });

  final AppPalette selected;
  final Brightness brightness;
  final ValueChanged<AppPalette> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          const gap = 12.0;
          final columns = constraints.maxWidth >= 520 ? 3 : 2;
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final palette in AppPalette.values)
                SizedBox(
                  width: width,
                  child: AppearancePaletteCard(
                    palette: palette,
                    brightness: brightness,
                    selected: palette == selected,
                    onTap: () => onChanged(palette),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class AppearancePaletteCard extends StatelessWidget {
  const AppearancePaletteCard({
    super.key,
    required this.palette,
    required this.brightness,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final Brightness brightness;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = palette.tokens(brightness);
    final current = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final scheme = AppTheme.scheme(palette, brightness);
    final border = selected ? current.primary : t.rune;
    Widget dot(Color color, String label) => Tooltip(
      message: label,
      child: Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: t.bone.withValues(alpha: 0.35)),
        ),
      ),
    );
    return Semantics(
      selected: selected,
      button: true,
      label: context.l10n.appearancePaletteSemantics(palette.label),
      excludeSemantics: true,
      child: Material(
        key: Key('palette-${palette.name}'),
        color: t.obsidian,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border, width: selected ? 2.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        palette.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(color: t.bone),
                      ),
                    ),
                    if (selected) Icon(Icons.check_circle, size: 18, color: t.bone),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: t.stone,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: t.oldGold.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Text(
                        context.l10n.appearancePaletteSample,
                        style: text.labelLarge?.copyWith(color: t.bone),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          context.l10n.appearancePaletteText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(color: t.boneMuted),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: t.ember,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Text(
                          context.l10n.appearancePaletteOk,
                          style: text.labelSmall?.copyWith(color: scheme.onPrimary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    dot(t.moss, context.l10n.appearanceDotHealing),
                    const SizedBox(width: 6),
                    dot(t.blood, context.l10n.appearanceDotDamage),
                    const SizedBox(width: 6),
                    dot(t.arcane, context.l10n.appearanceDotMagic),
                    const SizedBox(width: 6),
                    dot(t.oldGold, context.l10n.appearanceDotDetails),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
