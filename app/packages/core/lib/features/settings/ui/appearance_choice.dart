import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

class AppearanceChoice<T> extends StatelessWidget {
  const AppearanceChoice({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.options,
  });

  final T selected;
  final ValueChanged<T> onChanged;
  final List<(T, String, AppIcons, String)> options;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        expandedInsets: EdgeInsets.zero,
        segments: [
          for (final (value, label, icon, key) in options)
            ButtonSegment<T>(
              value: value,
              icon: AppIcon(icon, size: 18),
              label: Text(label, key: Key(key)),
            ),
        ],
        selected: {selected},
        onSelectionChanged: (values) => onChanged(values.single),
      ),
    );
  }
}
