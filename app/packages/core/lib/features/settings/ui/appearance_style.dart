import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/theme/component_widgets.dart' show optionTitleStyle;
import '../../../l10n/core_l10n.dart';
import '../data/appearance_controller.dart';

class AppearanceStyleChoice extends StatelessWidget {
  const AppearanceStyleChoice({
    super.key,
    required this.settings,
    required this.brightness,
    required this.onChanged,
  });

  final AppearanceSettings settings;
  final Brightness brightness;
  final ValueChanged<AppStyleKind> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        key: const Key('appearance-style'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (index, kind) in AppStyleKind.values.indexed) ...[
            if (index > 0) const SizedBox(width: 12),
            Expanded(
              child: _StyleOption(
                kind: kind,
                label: switch (kind) {
                  AppStyleKind.notebook => strings.appearanceStyleNotebook,
                  AppStyleKind.signage => strings.appearanceStyleSignage,
                },
                hint: switch (kind) {
                  AppStyleKind.notebook => strings.appearanceStyleNotebookHint,
                  AppStyleKind.signage => strings.appearanceStyleSignageHint,
                },
                preview: AppTheme.build(
                  brightness,
                  palette: settings.palette,
                  fonts: settings.fonts,
                  style: settings.style.copyWith(kind: kind),
                  activateFonts: false,
                ),
                selected: settings.styleKind == kind,
                onTap: () => onChanged(kind),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  const _StyleOption({
    required this.kind,
    required this.label,
    required this.hint,
    required this.preview,
    required this.selected,
    required this.onTap,
  });

  final AppStyleKind kind;
  final String label;
  final String hint;
  final ThemeData preview;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      hint: hint,
      excludeSemantics: true,
      child: Material(
        key: Key('appearance-style-${kind.name}'),
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: selected ? tokens.ember : tokens.rune, width: selected ? 2.5 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Theme(
                data: preview,
                child: Builder(builder: _sample),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(label, style: optionTitleStyle(context))),
                        if (selected) Icon(Icons.check, size: 18, color: tokens.ember),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(hint, style: text.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sample(BuildContext context) {
    final tokens = context.tokens;
    return StyleBackground(
      key: Key('appearance-style-sample-${kind.name}'),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: StyledCard(
          margin: EdgeInsets.zero,
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              RowIcon(AppIcons.sparkles, color: tokens.arcane),
              const SizedBox(width: 8),
              Expanded(
                child: UseMarkers(total: 4, spent: 1, color: tokens.arcane, size: 12, gap: 4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
