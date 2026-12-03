import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/network/api_error.dart';

import '../dnd5e_characters_controller.dart';
import '../models.dart';
import 'rest_rolls_page.dart';

mixin RestRollsActions on ConsumerState<RestRollsPage> {
  final Map<String, String> texts = {};
  final Map<String, TextEditingController> fields = {};
  bool busy = false;
  String? error;

  TextEditingController field(String key) =>
      fields.putIfAbsent(key, () => TextEditingController(text: texts[key] ?? ''));

  Dnd5eCharacterController get _controller =>
      ref.read(dnd5eCharacterControllerProvider(widget.characterId).notifier);

  int? value(String resourceId, int index, int sides) {
    final parsed = int.tryParse((texts['$resourceId-$index'] ?? '').trim());
    return parsed != null && parsed >= 1 && parsed <= sides ? parsed : null;
  }

  bool complete(List<CharacterResource> pending) => pending.every(
    (r) => List.generate(
      r.rollOnRest!.count,
      (i) => value(r.id, i, r.rollOnRest!.sides),
    ).every((v) => v != null),
  );

  void rolled(String resourceId, int index, int total) => setState(() {
    texts['$resourceId-$index'] = '$total';
    field('$resourceId-$index').text = '$total';
  });

  void typed(String resourceId, int index, String text) =>
      setState(() => texts['$resourceId-$index'] = text);

  Future<void> save(List<CharacterResource> pending) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      for (final r in pending) {
        final roll = r.rollOnRest!;
        await _controller.saveResourceRolls(r.id, [
          for (var i = 0; i < roll.count; i++) value(r.id, i, roll.sides)!,
        ]);
      }
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && context.canPop()) context.pop();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        busy = false;
        error = problemDetail(e) ?? describeCharacterError(e);
      });
    }
  }

  void disposeFields() {
    for (final f in fields.values) {
      f.dispose();
    }
  }
}
