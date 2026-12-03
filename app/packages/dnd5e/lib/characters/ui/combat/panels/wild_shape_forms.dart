import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';

import '../../../../catalog/data/beast_models.dart';
import '../../../../catalog/data/catalog_controllers.dart';
import '../../../../catalog/ui/beast_page.dart' show BeastTile;
import '../../../../l10n/dnd5e_l10n.dart';
import 'wild_shape_rules.dart';

class WildShapeForms extends ConsumerWidget {
  const WildShapeForms({super.key, required this.level, this.moon = false});

  final int level;
  final bool moon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final rules = wildShapeRules(level, moon: moon);
    final BeastQuery query = (
      maxCr: rules.maxCr,
      fly: rules.fly ? null : false,
      swim: rules.swim ? null : false,
    );
    final beasts = ref.watch(beastsProvider(query));
    final count = beasts.value?.length;
    return ExpansionTile(
      shape: const Border(),
      collapsedShape: const Border(),
      key: const Key('druid-wild-shape-forms'),
      tilePadding: EdgeInsets.zero,
      title: Text(count == null ? l.wildShapeFormsTitle : l.wildShapeFormsTitleCount(count)),
      subtitle: Text(l.wildShapeFormsSubtitle(rules.crText)),
      children: [
        beasts.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(12),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, _) => ListTile(
            title: Text(describeApiError(error)),
            trailing: IconButton(
              tooltip: l.wildShapeFormsRetry,
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(beastsProvider(query)),
            ),
          ),
          data: (list) => list.isEmpty
              ? ListTile(title: Text(l.wildShapeFormsEmpty))
              : Column(children: [for (final b in list) BeastTile(beast: b)]),
        ),
      ],
    );
  }
}
