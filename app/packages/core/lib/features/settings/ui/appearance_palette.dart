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
                Container(
                  key: Key('palette-sample-${palette.name}'),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(color: t.stone, borderRadius: BorderRadius.circular(4)),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          context.l10n.appearancePaletteSample,
                          style: text.titleSmall?.copyWith(color: t.bone),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                        decoration: BoxDecoration(
                          color: t.ember,
                          borderRadius: BorderRadius.circular(4),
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
                    Expanded(
                      child: Text(
                        palette.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall?.copyWith(color: t.bone),
                      ),
                    ),
                    if (selected) Icon(Icons.check, size: 18, color: t.ember),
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
