import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_core/features/session/data/models.dart';
import 'package:opentrpg_core/features/session/data/stash_repository.dart';

import 'item_fakes.dart';

StashItem makeStashItem({
  String id = 'st1',
  String? templateId = 't-sword',
  String name = 'Longsword',
  String category = 'Weapon',
  int quantity = 1,
  String? notes,
}) => StashItem(
  id: id,
  templateId: templateId,
  item: makeEffective(
    name: name,
    category: category,
    damageDice: category == 'Weapon' ? '1d8' : null,
  ),
  quantity: quantity,
  notes: notes,
);

class FakeStashRepository implements StashRepository {
  FakeStashRepository({
    List<StashItem> items = const [],
    this.copperPieces = 0,
    this.playersCanTake = false,
    this.inventory,
  }) : items = [...items];

  final List<StashItem> items;
  int copperPieces;
  bool playersCanTake;
  final FakeInventoryRepository? inventory;
  Object? error;

  final List<({String? templateId, ItemOverrides overrides, int quantity})> added = [];
  final List<({String itemId, int? quantity, String? notes})> updated = [];
  final List<String> removed = [];
  final List<({String itemId, String characterId, int quantity})> taken = [];
  final List<({String characterId, String characterItemId, int quantity})> returned = [];
  final List<int> goldChanges = [];
  final List<List<String>?> splits = [];

  PartyStash get snapshot => PartyStash(
    copperPieces: copperPieces,
    playersCanTakeFromStash: playersCanTake,
    items: [...items],
  );

  void _fail() {
    if (error != null) throw error!;
  }

  StashItem _with(StashItem item, {int? quantity, String? notes}) => StashItem(
    id: item.id,
    templateId: item.templateId,
    item: item.item,
    quantity: quantity ?? item.quantity,
    notes: notes ?? item.notes,
  );

  @override
  Future<PartyStash> get(String campaignId) async {
    _fail();
    return snapshot;
  }

  @override
  Future<StashItem> addItem(
    String campaignId, {
    String? templateId,
    ItemOverrides overrides = const ItemOverrides(),
    int quantity = 1,
    String? notes,
  }) async {
    _fail();
    added.add((templateId: templateId, overrides: overrides, quantity: quantity));
    final item = StashItem(
      id: 'st${items.length + 1}',
      templateId: templateId,
      item: EffectiveItem(name: overrides.name ?? templateId ?? 'Objeto'),
      quantity: quantity,
      notes: notes,
    );
    items.add(item);
    return item;
  }

  @override
  Future<StashItem> updateItem(
    String campaignId,
    String itemId, {
    int? quantity,
    String? notes,
    bool clearNotes = false,
  }) async {
    _fail();
    updated.add((itemId: itemId, quantity: quantity, notes: notes));
    final i = items.indexWhere((e) => e.id == itemId);
    items[i] = _with(items[i], quantity: quantity, notes: notes);
    return items[i];
  }

  @override
  Future<void> removeItem(String campaignId, String itemId) async {
    _fail();
    removed.add(itemId);
    items.removeWhere((e) => e.id == itemId);
  }

  @override
  Future<PartyStash> take(
    String campaignId,
    String itemId, {
    required String characterId,
    int quantity = 1,
  }) async {
    _fail();
    taken.add((itemId: itemId, characterId: characterId, quantity: quantity));
    final i = items.indexWhere((e) => e.id == itemId);
    final item = items[i];
    if (item.quantity <= quantity) {
      items.removeAt(i);
    } else {
      items[i] = _with(item, quantity: item.quantity - quantity);
    }
    inventory?.give(
      characterId,
      makeCharacterItem(
        id: 'from-$itemId',
        templateId: item.templateId,
        quantity: quantity,
        effective: item.item,
      ),
    );
    return snapshot;
  }

  @override
  Future<PartyStash> giveBack(
    String campaignId, {
    required String characterId,
    required String characterItemId,
    int quantity = 1,
  }) async {
    _fail();
    returned.add((characterId: characterId, characterItemId: characterItemId, quantity: quantity));
    final list = inventory?.items[characterId];
    final index = list?.indexWhere((e) => e.id == characterItemId) ?? -1;
    if (list != null && index >= 0) {
      final item = list[index];
      list.removeAt(index);
      items.add(
        StashItem(
          id: 'back-$characterItemId',
          templateId: item.templateId,
          item: item.effective,
          quantity: quantity,
        ),
      );
    }
    return snapshot;
  }

  @override
  Future<PartyStash> adjustGold(String campaignId, int deltaCp) async {
    _fail();
    goldChanges.add(deltaCp);
    copperPieces += deltaCp;
    return snapshot;
  }

  @override
  Future<PartyStash> splitGold(String campaignId, {List<String>? characterIds}) async {
    _fail();
    splits.add(characterIds);
    copperPieces = 0;
    return snapshot;
  }
}
