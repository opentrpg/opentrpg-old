import 'package:material_ui/material_ui.dart';

import '../characters/models.dart' show HpMode;
import '../l10n/dnd5e_l10n.dart';
import 'hit_point_modes.dart';

class HitPointModesSection extends StatelessWidget {
  const HitPointModesSection({
    super.key,
    required this.modes,
    required this.enabled,
    required this.onChanged,
  });

  final List<HitPointMode> modes;
  final bool enabled;
  final ValueChanged<Set<HpMode>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final allowed = {
      for (final m in modes)
        if (m.allowed) m.mode,
    };
    final seen = <HpMode>{};
    final shown = [
      for (final m in modes)
        if (seen.add(m.mode)) m,
    ];
    return Padding(
      key: const Key('campaign-rules-hp-modes'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.campaignRulesHpModesTitle, style: theme.textTheme.titleMedium),
          Text(l.campaignRulesHpModesHint, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final m in shown)
                FilterChip(
                  key: Key('campaign-rules-hp-mode-${kindOfHpMode(m.mode)}'),
                  label: Text(m.displayName),
                  selected: m.allowed,
                  onSelected: !enabled || (m.allowed && allowed.length == 1)
                      ? null
                      : (on) => onChanged(on ? {...allowed, m.mode} : allowed.difference({m.mode})),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
