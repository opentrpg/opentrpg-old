import 'package:material_ui/material_ui.dart';

import '../../../session/hit_point_modes.dart';
import '../../models.dart' show HpMode;

class HpModeChooser extends StatelessWidget {
  const HpModeChooser({
    super.key,
    required this.modes,
    required this.selected,
    required this.onSelected,
    this.keyPrefix = 'levelup-hp-mode',
  });

  final List<HitPointMode> modes;
  final HpMode? selected;
  final ValueChanged<HpMode> onSelected;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) => Wrap(
    key: Key(keyPrefix),
    alignment: WrapAlignment.center,
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final m in modes)
        ChoiceChip(
          key: Key('$keyPrefix-${kindOfHpMode(m.mode)}'),
          label: Text(m.displayName),
          selected: m.mode == selected,
          onSelected: (_) => onSelected(m.mode),
        ),
    ],
  );
}
