import 'package:material_ui/material_ui.dart';

import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';

enum OffsetUnit {
  hours(60),
  minutes(1);

  const OffsetUnit(this.factor);

  final int factor;

  String label(CoreLocalizations strings) => switch (this) {
    OffsetUnit.hours => strings.sessionsUnitHours,
    OffsetUnit.minutes => strings.sessionsUnitMinutes,
  };
}

class OffsetUnitDropdown extends StatelessWidget {
  const OffsetUnitDropdown({super.key, required this.value, required this.onChanged});

  final OffsetUnit value;
  final ValueChanged<OffsetUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: DropdownButton<OffsetUnit>(
        style: controlTextStyle(context),
        key: const Key('settings-offset-unit'),
        value: value,
        isExpanded: true,
        items: [
          for (final u in OffsetUnit.values)
            DropdownMenuItem(value: u, child: Text(u.label(strings))),
        ],
        onChanged: (unit) => onChanged(unit ?? value),
      ),
    );
  }
}
