import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/source_chip.dart';
import '../../domain/optional_rules.dart';
import 'optional_rule_stepper.dart';

export '../../domain/optional_rules.dart';

class OptionalRulesList extends StatelessWidget {
  const OptionalRulesList({
    super.key,
    required this.rules,
    required this.onChanged,
    this.enabled = true,
  });

  final List<OptionalRule> rules;
  final ValueChanged<List<OptionalRule>> onChanged;
  final bool enabled;

  void _replace(int at, OptionalRule rule) =>
      onChanged([for (var i = 0; i < rules.length; i++) i == at ? rule : rules[i]]);

  @override
  Widget build(BuildContext context) {
    if (rules.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rules.length; i++)
          OptionalRuleCard(
            rule: rules[i],
            enabled: enabled,
            onChanged: (rule) => _replace(i, rule),
          ),
      ],
    );
  }
}

class OptionalRuleCard extends StatelessWidget {
  const OptionalRuleCard({
    super.key,
    required this.rule,
    required this.onChanged,
    required this.enabled,
  });

  final OptionalRule rule;
  final ValueChanged<OptionalRule> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final id = 'optional-rule-${rule.index}';
    return Card(
      key: Key(id),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              key: Key('$id-switch'),
              value: rule.enabled,
              onChanged: enabled ? (on) => onChanged(rule.copyWith(enabled: on)) : null,
              title: Text(rule.name.isEmpty ? rule.index : rule.name),
              subtitle: rule.description.isEmpty ? null : Text(rule.description),
            ),
            if (rule.source case final String source)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SourceChip(source),
              ),
            if (rule.enabled)
              for (final parameter in rule.parameters)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: OptionalRuleStepper(
                    key: Key('$id-${parameter.index}'),
                    id: '$id-${parameter.index}',
                    parameter: parameter,
                    value: rule.valueOf(parameter),
                    style: theme.textTheme.bodyMedium,
                    onChanged: enabled
                        ? (v) =>
                              onChanged(rule.copyWith(values: {...rule.values, parameter.index: v}))
                        : null,
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
