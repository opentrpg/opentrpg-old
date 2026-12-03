import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';

import '../../repository/entity_api.dart';
import '../combat/combat_errors.dart';

export '../../repository/entity_api.dart';

Future<bool> runEntity(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function(EntityRepository repository) action, {
  String? success,
  String? inventoryOf,
}) => runCombat(context, () async {
  await action(ref.read(entityRepositoryProvider));
  ref.invalidate(characterControllerProvider);
  ref.invalidate(entityOpenSeatsProvider);
  if (inventoryOf != null) ref.invalidate(inventoryControllerProvider(inventoryOf));
}, success: success);
