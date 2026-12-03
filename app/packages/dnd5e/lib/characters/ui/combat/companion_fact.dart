import 'package:material_ui/material_ui.dart';

import 'combat_support.dart';

class CompanionFact extends StatelessWidget {
  const CompanionFact({super.key, required this.label, this.text, this.value})
    : assert((text == null) != (value == null));

  final String label;
  final String? text;
  final Widget? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('$label ', style: theme.textTheme.bodySmall),
        DefaultTextStyle.merge(
          style: numericStyle(theme.textTheme.titleMedium),
          child: value ?? Text(text!),
        ),
      ],
    );
  }
}
