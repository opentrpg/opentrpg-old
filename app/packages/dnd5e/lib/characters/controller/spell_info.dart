import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_repository.dart';
import '../../catalog/data/models.dart' show SpellSummary;
import '../data/retraining_models.dart';
import '../dnd5e_characters_repository.dart';
import '../models.dart';

Duration? _noRetry(int retryCount, Object error) => null;

final spellInfoProvider = FutureProvider.autoDispose.family<Map<String, SpellSummary>, String>((
  ref,
  key,
) async {
  final catalog = ref.watch(catalogRepositoryProvider);
  final indexes = key.isEmpty ? const <String>[] : key.split(',');
  final found = await Future.wait(
    indexes.map((index) async {
      try {
        return await catalog.spellDetail(index);
      } catch (_) {
        return null;
      }
    }),
  );
  return {for (final spell in found) ?spell?.index: spell!};
}, retry: _noRetry);

String spellInfoKey(Iterable<String> indexes) => (indexes.toSet().toList()..sort()).join(',');

final retrainingProvider = FutureProvider.autoDispose.family<Retraining, String>(
  (ref, id) => ref.watch(dnd5eCharactersRepositoryProvider).retraining(id),
  retry: _noRetry,
);

final invalidChoicesProvider = FutureProvider.autoDispose.family<InvalidChoices, String>(
  (ref, id) => ref.watch(dnd5eCharactersRepositoryProvider).invalidChoices(id),
  retry: _noRetry,
);

final spellPreparationProvider = FutureProvider.autoDispose.family<SpellPreparation, String>(
  (ref, id) => ref.watch(dnd5eCharactersRepositoryProvider).spellPreparation(id),
  retry: _noRetry,
);
