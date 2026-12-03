import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import 'pin_color_dot.dart';

class PinColorPicker extends StatelessWidget {
  const PinColorPicker({super.key, required this.selected, required this.onSelected});

  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        PinColorDot(
          key: const Key('pin-color-none'),
          color: null,
          selected: selected == null,
          onTap: () => onSelected(null),
        ),
        for (final hex in pinColors)
          PinColorDot(
            key: Key('pin-color-$hex'),
            color: parsePinColor(hex),
            selected: selected == hex,
            onTap: () => onSelected(hex),
          ),
      ],
    );
  }
}
