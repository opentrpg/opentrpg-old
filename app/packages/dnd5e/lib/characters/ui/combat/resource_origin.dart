import 'package:material_ui/material_ui.dart';

import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'clamped_description.dart';

VoidCallback? resourceOriginOpener(
  BuildContext context,
  CharacterDetail character,
  CharacterResource resource,
) {
  final l = context.l5e;
  final index = resource.sourceIndex;
  final description = resource.sourceDescription;
  void sheet() =>
      showRulesTextSheet(context, resource.name, description ?? l.resourcesNoDescription);
  switch (resource.sourceKind) {
    case 'feature' || 'companion' when index != null:
      return () => openFeatureDetail(context, index);
    case 'spell' when index != null:
      return () => openSpellDetail(context, index);
    case 'trait':
      final trait = resource.name.replaceFirst(RegExp(r' \((raza|subraza)\)$'), '');
      return () => showRulesTextSheet(context, trait, description ?? l.resourcesNoDescription);
    case 'option' || 'feat':
      return description == null && index == null ? null : sheet;
    default:
      return description == null ? null : sheet;
  }
}
