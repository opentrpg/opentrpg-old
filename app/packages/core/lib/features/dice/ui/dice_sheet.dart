import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/components.dart';
import '../../../l10n/core_l10n.dart';
import '../data/dice_controller.dart';
import '../domain/dice_expression.dart';
import '../domain/dice_expression_edit.dart';
import 'dice_history_section.dart';
import 'dice_result_view.dart';

export 'dice_result_view.dart';
export 'dice_roll.dart';

const _quickDice = [4, 6, 8, 10, 12, 20, 100];

Future<void> showDiceSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => const DiceSheet(),
);

class DiceSheet extends ConsumerStatefulWidget {
  const DiceSheet({super.key, this.embedded = false});

  final bool embedded;

  @override
  ConsumerState<DiceSheet> createState() => _DiceSheetState();
}

class _DiceSheetState extends ConsumerState<DiceSheet> {
  final _controller = TextEditingController();
  AdvantageMode _mode = AdvantageMode.normal;
  DiceResult? _last;
  RollKind _lastKind = RollKind.check;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addDie(int sides) {
    setState(() {
      _controller.text = addDieToExpression(_controller.text, sides);
      _error = null;
    });
  }

  void _roll(String text, {String? label, RollKind kind = RollKind.check}) {
    if (text.trim().isEmpty) {
      setState(() => _error = context.l10n.diceErrorEmpty);
      return;
    }
    try {
      final expression = DiceExpression.parse(text).withAdvantage(_mode);
      final result = expression.roll(ref.read(diceRandomProvider));
      ref.read(diceControllerProvider.notifier).record(result, label: label, kind: kind);
      setState(() {
        _last = result;
        _lastKind = kind;
        _error = null;
      });
    } on FormatException catch (error) {
      setState(() => _error = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(diceControllerProvider);
    final controller = ref.read(diceControllerProvider.notifier);
    if (widget.embedded) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: _content(context, theme, state, controller),
      );
    }
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: .85,
        minChildSize: .4,
        maxChildSize: .95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            Text(context.l10n.diceTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            ..._content(context, theme, state, controller),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    ThemeData theme,
    DiceState state,
    DiceController controller,
  ) {
    final l = context.l10n;
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final sides in _quickDice)
            FilledButton.tonal(
              key: Key('die-d$sides'),
              style: tonalButtonStyle(context),
              onPressed: () => _addDie(sides),
              child: Text('d$sides'),
            ),
        ],
      ),
      const SizedBox(height: 12),
      TextField(
        key: const Key('dice-expression'),
        controller: _controller,
        autocorrect: false,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          labelText: l.diceExpressionLabel,
          hintText: '2d6+3, 4d6kh3, adv+5…',
          errorText: _error,
          suffixIcon: IconButton(
            tooltip: l.diceClear,
            icon: const Icon(Icons.backspace_outlined),
            onPressed: () => setState(() {
              _controller.clear();
              _error = null;
            }),
          ),
        ),
        onSubmitted: _roll,
      ),
      const SizedBox(height: 8),
      SegmentedButton<AdvantageMode>(
        key: const Key('dice-advantage'),
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: AdvantageMode.normal, label: Text(l.diceModeNormal)),
          ButtonSegment(value: AdvantageMode.advantage, label: Text(l.diceModeAdvantage)),
          ButtonSegment(value: AdvantageMode.disadvantage, label: Text(l.diceModeDisadvantage)),
        ],
        selected: {_mode},
        onSelectionChanged: (s) => setState(() => _mode = s.first),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(l.diceAdvantageNote, style: theme.textTheme.bodySmall),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: FilledButton.icon(
              key: const Key('dice-roll'),
              onPressed: () => _roll(_controller.text),
              icon: const Icon(Icons.casino_outlined),
              label: Text(l.diceRoll),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.outlined(
            key: const Key('dice-favorite-add'),
            tooltip: l.diceFavoriteSave,
            onPressed: () {
              final parsed = DiceExpression.tryParse(_controller.text);
              if (parsed == null) {
                setState(() => _error = l.diceFavoriteInvalid);
                return;
              }
              if (!state.favorites.contains(parsed.toString())) {
                controller.toggleFavorite(parsed.toString());
              }
            },
            icon: const Icon(Icons.star_outline),
          ),
        ],
      ),
      if (_last != null)
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: DiceResultView(result: _last!, kind: _lastKind),
        ),
      ...diceHistoryChildren(context, state: state, controller: controller, onRoll: _roll),
    ];
  }
}
