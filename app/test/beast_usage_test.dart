import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/beast_labels.dart';
import 'package:opentrpg_dnd5e/catalog/ui/beast_statblock.dart';
import 'package:opentrpg_dnd5e/characters/data/companion/companion_character.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/companion_attack_tile.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'beast_usage_fixtures.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('the usage labels follow the shape of the server usage', () {
    final en = lookupDnd5eLocalizations(const Locale('en'));
    final es = lookupDnd5eLocalizations(const Locale('es'));
    final core = lookupCoreLocalizations(const Locale('en'));
    final newt = Beast.fromJson(emberNewtJson());
    final labels = [
      for (final a in [...newt.traits.map((t) => t.usage), ...newt.actions.map((a) => a.usage)])
        beastUsageLabel(en, core, a),
    ];

    expect(labels, [
      'Recharges after a short or long rest',
      'Recharge 5–6',
      '3/Day',
      'Recharges after a long rest',
    ]);
    expect(beastUsageLabel(en, core, newt.legendaryActions.single.usage), 'Recharge 6');
    expect(beastUsageLabel(es, core, newt.actions[1].usage), '3/día');
    expect(
      beastUsageLabel(en, core, const BeastUsage(max: 2, recharge: 'Scene')),
      '2 uses (Each scene)',
    );
    expect(beastUsageLabel(en, core, null), isNull);
  });

  testWidgets('the stat block shows the usage after the name', (tester) async {
    await _pump(tester, BeastStatblock(beast: Beast.fromJson(giantSpiderJson()), shrinkWrap: true));

    expect(find.text('Web (Recharge 5–6)'), findsOneWidget);
    expect(find.text('Bite'), findsOneWidget);
  });

  testWidgets('the stat block labels traits and every action list', (tester) async {
    await _pump(tester, BeastStatblock(beast: Beast.fromJson(emberNewtJson()), shrinkWrap: true));

    expect(find.text('Stubborn Spark (Recharges after a short or long rest)'), findsOneWidget);
    expect(find.text('Glow (3/Day)'), findsOneWidget);
    expect(find.text('Flare (Recharge 6)'), findsOneWidget);
  });

  testWidgets('a companion attack shows the same label', (tester) async {
    final attack = CompanionAttack.fromJson(companionAttackJson());
    await _pump(tester, CompanionAttackTile(attack: attack, position: 0));

    expect(find.text('Peck (2 uses, recharge after a long rest)'), findsOneWidget);
  });
}
