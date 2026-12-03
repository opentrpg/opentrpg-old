import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class AppearanceFontOption extends StatelessWidget {
  const AppearanceFontOption({
    super.key,
    required this.label,
    required this.sample,
    required this.style,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String sample;
  final TextStyle style;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 22,
                color: selected ? theme.colorScheme.primary : tokens.boneMuted,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.titleMedium?.merge(style).copyWith(color: tokens.bone),
                    ),
                    Text(
                      sample,
                      style: theme.textTheme.bodyMedium
                          ?.merge(style)
                          .copyWith(color: tokens.boneMuted, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
