import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../data/retraining_models.dart';
import '../dnd5e_characters_controller.dart';
import '../domain/character_format.dart' show abilityAbbreviation, abilityName;
import '../domain/class_theme.dart';
import '../models.dart';
import 'level_up/level_up_widgets.dart';

/// "Cambiar mejoras y dotes" (`/characters/:id/retraining`): every Ability
/// Score Improvement or feat chosen at a level can be chosen again, as an
/// improvement (two points) or as another feat. DMs and the owner of a draft
/// change it at once; the owner of an active character sends it to the DM.
class RetrainingPage extends ConsumerStatefulWidget {
  const RetrainingPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<RetrainingPage> createState() => _RetrainingPageState();
}

class _RetrainingPageState extends ConsumerState<RetrainingPage> {
  /// The choice being changed.
  String? _editing;

  /// True: a feat; false: an ability improvement.
  bool _feat = false;
  final Map<String, int> _asi = {};
  String? _pickedFeat;
  String? _ability;
  bool _busy = false;
  String? _error;

  static const _points = 2;

  void _edit(RetrainChoice choice) => setState(() {
    _editing = _editing == choice.choiceId ? null : choice.choiceId;
    _feat = choice.featIndex != null;
    _asi
      ..clear()
      ..addAll(choice.asi ?? const {});
    _pickedFeat = choice.featIndex;
    _ability = choice.ability;
    _error = null;
  });

  int get _spent => _asi.values.fold(0, (a, b) => a + b);

  bool _complete(RetrainChoice choice) {
    if (!_feat) return _spent == _points;
    final feat = choice.feats.where((f) => f.index == _pickedFeat).firstOrNull;
    if (feat == null || !feat.eligible) return false;
    final increase = feat.abilityIncrease;
    return increase == null || !increase.needsPick || _ability != null;
  }

  bool _unchanged(RetrainChoice choice) {
    if (_feat) return choice.featIndex == _pickedFeat && (choice.ability == _ability || _ability == null);
    final before = choice.asi ?? const {};
    final now = {for (final e in _asi.entries) if (e.value > 0) e.key: e.value};
    return before.length == now.length && now.entries.every((e) => before[e.key] == e.value);
  }

  Future<void> _confirm(RetrainChoice choice) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final feat = choice.feats.where((f) => f.index == _pickedFeat).firstOrNull;
    final increase = feat?.abilityIncrease;
    try {
      final result = await ref
          .read(dnd5eCharacterControllerProvider(widget.characterId).notifier)
          .retrain(
            choiceId: choice.choiceId,
            asi: _feat ? null : {for (final e in _asi.entries) if (e.value > 0) e.key: e.value},
            feat: _feat ? _pickedFeat : null,
            ability: _feat && increase != null
                ? _ability ?? (increase.needsPick ? null : increase.options.first)
                : null,
          );
      if (!mounted) return;
      ref.invalidate(retrainingProvider(widget.characterId));
      showAppMessageWith(
        messenger,
        result is PendingApproval ? 'Enviado al DM para aprobación' : 'Cambio guardado.',
        key: const Key('retrain-message'),
      );
      setState(() {
        _busy = false;
        _editing = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = problemDetail(error) ?? describeCharacterError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final planAsync = ref.watch(retrainingProvider(widget.characterId));
    final character = ref.watch(characterControllerProvider(widget.characterId)).value;
    return Scaffold(
      key: const Key('retraining'),
      appBar: AppBar(title: const Text('Cambiar mejoras y dotes')),
      body: planAsync.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeCharacterError(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(retrainingProvider(widget.characterId)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
        data: (plan) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            if (plan.choices.isEmpty)
              const Text(
                'Todavía no elegiste ninguna mejora de característica ni dote al subir de nivel.',
                key: Key('retraining-empty'),
              ),
            for (final choice in plan.choices) _choice(choice, character),
          ],
        ),
      ),
    );
  }

  String _className(String classIndex, CharacterDetail? character) =>
      classThemes[classIndex]?.labelEs ??
      character?.classes.where((c) => c.classIndex == classIndex).map((c) => c.className).firstOrNull ??
      classIndex;

  String _current(RetrainChoice choice) {
    if (choice.featName case final name?) {
      return choice.ability == null ? 'Dote: $name' : 'Dote: $name (+1 ${abilityAbbreviation(choice.ability!)})';
    }
    return [
      for (final e in (choice.asi ?? const <String, int>{}).entries) '+${e.value} ${abilityName(e.key)}',
    ].join(', ');
  }

  Widget _choice(RetrainChoice choice, CharacterDetail? character) {
    final editing = _editing == choice.choiceId;
    return Padding(
      key: Key('retrain-${choice.choiceId}'),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LevelUpHeading(
            'Nivel ${choice.level} de ${_className(choice.classIndex, character)}',
            subtitle: _current(choice),
            trailing: TextButton(
              key: Key('retrain-edit-${choice.choiceId}'),
              onPressed: _busy ? null : () => _edit(choice),
              child: Text(editing ? 'Cancelar' : 'Cambiar'),
            ),
          ),
          if (editing) ..._editor(choice),
        ],
      ),
    );
  }

  List<Widget> _editor(RetrainChoice choice) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return [
      SegmentedButton<bool>(
        key: const Key('retrain-kind'),
        segments: const [
          ButtonSegment(value: false, label: Text('Mejora de característica')),
          ButtonSegment(value: true, label: Text('Dote')),
        ],
        selected: {_feat},
        onSelectionChanged: (value) => setState(() {
          _feat = value.first;
          _error = null;
        }),
      ),
      const SizedBox(height: 12),
      if (!_feat) ...[
        Text('Reparte $_points puntos (quedan ${_points - _spent}).', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 4),
        for (final ability in abilityKeys) _asiRow(choice, ability),
      ] else ...[
        for (final feat in choice.feats)
          LevelUpOptionCard(
            key: Key('retrain-feat-${feat.index}'),
            option: feat,
            selected: _pickedFeat == feat.index,
            onTap: () => setState(() {
              _pickedFeat = _pickedFeat == feat.index ? null : feat.index;
              _ability = null;
              _error = null;
            }),
          ),
        if (choice.feats.where((f) => f.index == _pickedFeat).firstOrNull case final feat?
            when feat.abilityIncrease?.needsPick ?? false) ...[
          const SizedBox(height: 8),
          Text('${feat.name} sube +${feat.abilityIncrease!.amount} a:', style: theme.textTheme.titleSmall),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final ability in feat.abilityIncrease!.options)
                ChoiceChip(
                  key: Key('retrain-ability-$ability'),
                  label: Text(abilityAbbreviation(ability)),
                  selected: _ability == ability,
                  onSelected: (_) => setState(() => _ability = ability),
                ),
            ],
          ),
        ],
      ],
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(_error!, key: const Key('retrain-error'), style: TextStyle(color: tokens.blood)),
        ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: OfflineAware(
          builder: (context, canWrite) => FilledButton.icon(
            key: const Key('retrain-confirm'),
            onPressed: canWrite && !_busy && _complete(choice) && !_unchanged(choice)
                ? () => _confirm(choice)
                : null,
            icon: _busy
                ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.check),
            label: const Text('Guardar cambio'),
          ),
        ),
      ),
    ];
  }

  Widget _asiRow(RetrainChoice choice, String ability) {
    final points = _asi[ability] ?? 0;
    final score = choice.score(ability);
    final canAdd = _spent < _points && points < _points && score + points < choice.max(ability);
    return Row(
      key: Key('retrain-asi-$ability'),
      children: [
        Expanded(child: Text(abilityName(ability))),
        Text(points == 0 ? '$score' : '$score → ${score + points}'),
        IconButton(
          key: Key('retrain-asi-$ability-minus'),
          tooltip: 'Quitar un punto',
          onPressed: points > 0 ? () => setState(() => _asi[ability] = points - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        IconButton(
          key: Key('retrain-asi-$ability-plus'),
          tooltip: 'Sumar un punto',
          onPressed: canAdd ? () => setState(() => _asi[ability] = points + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
