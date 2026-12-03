import 'package:opentrpg_dnd5e/catalog/data/npc_name_models.dart';

import 'catalog_fake_base.dart';

const defaultNpcNameTable = NpcNameTable(
  index: 'srd-generic',
  starts: ['al', 'bren', 'cor'],
  middles: ['', 'a'],
  ends: ['an', 'ek', 'in'],
);

mixin CatalogNpcFake on CatalogFakeBase {
  List<NpcNameTable> get npcNameTables;

  Future<List<NpcNameTable>> npcNames({String? campaignId}) async {
    fail();
    return npcNameTables;
  }
}
