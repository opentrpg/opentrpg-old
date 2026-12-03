import 'package:material_ui/material_ui.dart';

import '../../catalog/ui/catalog_detail_links.dart';
import '../../ui/action_type.dart';
import '../../ui/spell_category.dart';

ListTile sheetSpellTile(
  BuildContext context, {
  required Key key,
  required String spellIndex,
  required String name,
  required String? category,
  required String? castingTime,
  required String detail,
  String? chip,
}) {
  return ListTile(
    key: key,
    dense: true,
    contentPadding: EdgeInsets.zero,
    leading: SpellCategoryIcon(category),
    title: Text(name),
    subtitle: CastingTimeSubtitle(castingTime: castingTime, text: detail),
    onTap: () => openSpellDetail(context, spellIndex),
    trailing: chip == null ? null : Chip(label: Text(chip), visualDensity: VisualDensity.compact),
  );
}
