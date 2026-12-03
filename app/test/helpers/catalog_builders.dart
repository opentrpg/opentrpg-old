import 'package:opentrpg_dnd5e/catalog/data/models.dart';

const fakeAttributionText =
    'Este trabajo incluye material del SRD 5.1 bajo licencia Creative Commons Attribution 4.0.';

SpellSummary makeSpell({
  String index = 'fireball',
  String name = 'Fireball',
  int level = 3,
  String school = 'Evocation',
  bool concentration = false,
  bool ritual = false,
  String? source,
  String? category,
}) => SpellSummary(
  index: index,
  name: name,
  level: level,
  school: school,
  concentration: concentration,
  ritual: ritual,
  source: source,
  category: category,
);

ItemSummary makeItem({
  String id = 'i1',
  String name = 'Longsword',
  String? index,
  String category = 'Weapon',
  int? costCp = 1500,
}) => ItemSummary(id: id, name: name, index: index, category: category, costCp: costCp);

typedef SpellCall = ({String? search, int? level, String? classIndex, int page, int pageSize});
