import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';

const hitPointsMaxField = 'hitPointsMax';

sealed class HpMaxChoice {
  const HpMaxChoice();
}

class HpMaxValue extends HpMaxChoice {
  const HpMaxValue(this.value);

  final int value;
}

class HpMaxReset extends HpMaxChoice {
  const HpMaxReset();
}

class HpMaxDialog extends StatefulWidget {
  const HpMaxDialog({super.key, required this.value, required this.overridden});

  final int value;
  final bool overridden;

  @override
  State<HpMaxDialog> createState() => _HpMaxDialogState();
}

class _HpMaxDialogState extends State<HpMaxDialog> {
  late final _controller = TextEditingController(text: '${widget.value}');
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value < 1 || value > 999) {
      setState(() => _error = context.l5e.vitalsMaxRange);
      return;
    }
    Navigator.of(context).pop(HpMaxValue(value));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return AlertDialog(
      title: Text(l.vitalsMaxTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('hp-max-field'),
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.vitalsMaxTitle, errorText: _error),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 8),
          Text(
            widget.overridden ? l.vitalsMaxOverridden : l.vitalsMaxManual,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.vitalsCancel)),
        if (widget.overridden)
          TextButton(
            key: const Key('hp-max-reset'),
            onPressed: () => Navigator.of(context).pop(const HpMaxReset()),
            child: Text(l.vitalsMaxResetButton),
          ),
        FilledButton(key: const Key('hp-max-save'), onPressed: _save, child: Text(l.vitalsSave)),
      ],
    );
  }
}
