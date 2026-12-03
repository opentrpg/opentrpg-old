import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/measures.dart';

class HeightWeightFields extends ConsumerStatefulWidget {
  const HeightWeightFields({
    super.key,
    required this.campaignId,
    required this.keyPrefix,
    required this.initialHeight,
    required this.initialWeight,
    required this.onHeightChanged,
    required this.onWeightChanged,
    this.raceIndex,
    this.subraceIndex,
  });

  final String campaignId;
  final String keyPrefix;
  final String initialHeight;
  final String initialWeight;
  final ValueChanged<String> onHeightChanged;
  final ValueChanged<String> onWeightChanged;

  final String? raceIndex;
  final String? subraceIndex;

  @override
  ConsumerState<HeightWeightFields> createState() => _HeightWeightFieldsState();
}

class _HeightWeightFieldsState extends ConsumerState<HeightWeightFields> {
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
    final prefix = widget.keyPrefix;
    final title = Text(l10n.heightWeightTitle, style: theme.textTheme.titleSmall);
    final header = ref
        .watch(campaignSystemUiProvider(widget.campaignId))
        .heightWeightRoller(
          HeightWeightScope(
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
        header ?? Row(children: [Expanded(child: title)]),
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
                  labelText: l10n.heightWeightHeightLabel,
                  helperText: l10n.heightWeightHeightHelper,
                ),
                onChanged: widget.onHeightChanged,
                validator: (v) => measureError(
                  v ?? '',
                  min: minHeightInches,
                  max: maxHeightInches,
                  label: l10n.measuresHeightLabel,
                  unit: l10n.measuresHeightUnit,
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
                decoration: InputDecoration(labelText: l10n.heightWeightWeightLabel),
                onChanged: widget.onWeightChanged,
                validator: (v) => measureError(
                  v ?? '',
                  min: minWeightPounds,
                  max: maxWeightPounds,
                  label: l10n.measuresWeightLabel,
                  unit: l10n.measuresWeightUnit,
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
