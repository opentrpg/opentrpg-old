import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'character_fakes.dart';
import 'fakes.dart';
import 'item_fake_models.dart';

class FakeInventoryRepository implements InventoryRepository {
  FakeInventoryRepository({
    Map<String, List<CharacterItem>> items = const {},
    Map<String, int> money = const {},
    this.requiresApproval = false,
    this.templates = const {},
  }) : items = {
         for (final e in items.entries) e.key: [...e.value],
       },
       money = {...money};

  final Map<String, List<CharacterItem>> items;
  final Map<String, int> money;
  final bool requiresApproval;

  final Map<String, EffectiveItem> templates;
  Object? error;

  final List<({String? templateId, int quantity, ItemOverrides overrides})> added = [];
  final List<({String itemId, InventoryPatch patch})> patches = [];
  final List<String> used = [];
  final List<({String itemId, int? quantity})> removed = [];
  final List<({int delta, String reason})> moneyChanges = [];

  void _fail() {
    if (error != null) throw error!;
  }

  List<CharacterItem> _of(String id) => items.putIfAbsent(id, () => []);

  static bool _attuned(CharacterItem item) => item.system['attuned'] == true;

  static CharacterItem _withAttuned(CharacterItem item, bool? attuned) =>
      attuned == null ? item : item.copyWith(system: {...item.system, 'attuned': attuned});

  Inventory snapshot(String characterId) {
    final list = _of(characterId);
    return Inventory(
      items: [...list],
      money: money[characterId] ?? 0,
      totalWeight: 12.5,
      system: {'carryCapacity': 240, 'attunedCount': list.where(_attuned).length},
    );
  }

  void give(String characterId, CharacterItem item) => _of(characterId).add(item);

  @override
  Future<Inventory> get(String characterId) async {
    _fail();
    return snapshot(characterId);
  }

  @override
  Future<InventoryWriteResult> add(
    String characterId, {
    String? templateId,
    int quantity = 1,
    ItemOverrides overrides = const ItemOverrides(),
  }) async {
    _fail();
    added.add((templateId: templateId, quantity: quantity, overrides: overrides));
    if (requiresApproval) {
      return InventoryPending(makeChangeRequest(type: 'AddItem', payload: const {}));
    }
    final base = templateId == null ? null : templates[templateId];
    _of(characterId).add(
      makeCharacterItem(
        id: 'new${added.length}',
        templateId: templateId,
        quantity: quantity,
        overrides: overrides,
        effective: base ?? makeEffective(name: overrides.name ?? 'Objeto'),
      ),
    );
    return const InventoryApplied();
  }

  @override
  Future<CharacterItem> patch(String characterId, String itemId, InventoryPatch patch) async {
    _fail();
    patches.add((itemId: itemId, patch: patch));
    final list = _of(characterId);
    final index = list.indexWhere((i) => i.id == itemId);
    if (index < 0) throw dioError(404);
    final attuned = patch.system?['attuned'] as bool?;
    if (attuned == true &&
        !_attuned(list[index]) &&
        list.where(_attuned).length >= maxAttunedItems) {
      final drop = patch.system?['replaceAttunedItemId'] as String?;
      if (drop == null) {
        throw dioError(
          409,
          data: {'detail': 'Ya estás sintonizado con 3 objetos.', 'code': 'attunement-limit'},
        );
      }
      final dropIndex = list.indexWhere((i) => i.id == drop && _attuned(i));
      if (dropIndex < 0) throw dioError(400);
      list[dropIndex] = _withAttuned(list[dropIndex], false);
    }
    list[index] = _withAttuned(
      list[index].copyWith(equipped: patch.equipped, notes: patch.notes),
      attuned,
    );
    return list[index];
  }

  @override
  Future<void> use(String characterId, String itemId, {int amount = 1}) async {
    _fail();
    used.add(itemId);
    final list = _of(characterId);
    final index = list.indexWhere((i) => i.id == itemId);
    if (index < 0) throw dioError(404);
    final left = list[index].quantity - amount;
    if (left <= 0) {
      list.removeAt(index);
    } else {
      list[index] = list[index].copyWith(quantity: left);
    }
  }

  @override
  Future<InventoryWriteResult> remove(String characterId, String itemId, {int? quantity}) async {
    _fail();
    removed.add((itemId: itemId, quantity: quantity));
    if (requiresApproval) {
      return InventoryPending(makeChangeRequest(type: 'RemoveItem', payload: const {}));
    }
    final list = _of(characterId);
    final index = list.indexWhere((i) => i.id == itemId);
    if (index < 0) throw dioError(404);
    final left = quantity == null ? 0 : list[index].quantity - quantity;
    if (left <= 0) {
      list.removeAt(index);
    } else {
      list[index] = list[index].copyWith(quantity: left);
    }
    return const InventoryApplied();
  }

  @override
  Future<InventoryWriteResult> adjustMoney(
    String characterId, {
    required int delta,
    required String reason,
  }) async {
    _fail();
    moneyChanges.add((delta: delta, reason: reason));
    if (requiresApproval) {
      return InventoryPending(makeChangeRequest(type: 'AdjustMoney', payload: const {}));
    }
    money[characterId] = (money[characterId] ?? 0) + delta;
    return const InventoryApplied();
  }
}
