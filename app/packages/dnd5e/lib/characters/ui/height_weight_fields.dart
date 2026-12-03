import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/measures.dart';
import '../height_weight_roller.dart';

class HeightWeightFields extends StatefulWidget {
  const HeightWeightFields({
    super.key,
    required this.keyPrefix,
    required this.initialHeight,
    required this.initialWeight,
    required this.onHeightChanged,
    required this.onWeightChanged,
    this.raceIndex,
    this.subraceIndex,
  });

  final String keyPrefix;
  final String initialHeight;
  final String initialWeight;
  final ValueChanged<String> onHeightChanged;
  final ValueChanged<String> onWeightChanged;

  final String? raceIndex;
  final String? subraceIndex;

  @override
  State<HeightWeightFields> createState() => _HeightWeightFieldsState();
}

class _HeightWeightFieldsState extends State<HeightWeightFields> {
  late final _height = TextEditingController(text: widget.initialHeight);
  late final _weight = TextEditingController(text: widget.initialWeight);

  @override
  void dispose() {
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _onRolled(int heightInches, int weightPounds) {
    _height.text = '$heightInches';
    _weight.text = '$weightPounds';
    widget.onHeightChanged(_height.text);
    widget.onWeightChanged(_weight.text);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final l = context.l5e;
    final prefix = widget.keyPrefix;
    final title = Text(l10n.heightWeightTitle, style: theme.textTheme.titleSmall);
    final header = Dnd5eHeightWeightRoller(
      scope: HeightWeightScope(
        title: title,
        keyPrefix: prefix,
        raceIndex: widget.raceIndex,
        subraceIndex: widget.subraceIndex,
        onRolled: _onRolled,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        header,
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                key: Key('$prefix-height'),
                controller: _height,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(
                  labelText: l.heightWeightHeightLabel,
                  helperText: l.heightWeightHeightHelper,
                ),
                onChanged: widget.onHeightChanged,
                validator: (v) => measureError(
                  v ?? '',
                  min: minHeightInches,
                  max: maxHeightInches,
                  label: l10n.measuresHeightLabel,
                  unit: l.measuresHeightUnit,
                  l10n: l10n,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextFormField(
                key: Key('$prefix-weight'),
                controller: _weight,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                decoration: InputDecoration(labelText: l.heightWeightWeightLabel),
                onChanged: widget.onWeightChanged,
                validator: (v) => measureError(
                  v ?? '',
                  min: minWeightPounds,
                  max: maxWeightPounds,
                  label: l10n.measuresWeightLabel,
                  unit: l.measuresWeightUnit,
                  l10n: l10n,
                ),
              ),
            ),
          ],
        ),
        ListenableBuilder(
          listenable: Listenable.merge([_height, _weight]),
          builder: (context, _) {
            final text = formatHeightAndWeight(
              parseMeasure(_height.text, min: minHeightInches, max: maxHeightInches),
              parseMeasure(_weight.text, min: minWeightPounds, max: maxWeightPounds),
            );
            return text == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      text,
                      key: Key('$prefix-height-weight-preview'),
                      style: theme.textTheme.bodySmall,
                    ),
                  );
          },
        ),
      ],
    );
  }
}
