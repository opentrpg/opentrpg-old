import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/ui/rules/optional_rules_list.dart';

final _rules = optionalRulesFromJson([
  {
    'index': 'heroic-points',
    'kind': 'resource-pool',
    'name': 'Heroic points',
    'description': 'Heroes keep more than one point.',
    'source': 'homebrew',
    'parameters': [
      {
        'index': 'maxPoints',
        'name': 'Puntos máximos',
        'min': 1,
        'max': 3,
        'default': 2,
        'language': 'es',
        'original': {'language': 'en', 'name': 'Max points'},
      },
    ],
    'enabled': true,
    'values': {'maxPoints': 3},
  },
  {
    'index': 'odd-rule',
    'kind': 'never-seen-before',
    'name': 'Odd rule',
    'description': 'A kind the app does not know.',
    'source': 'srd',
    'parameters': [
      {
        'index': 'level',
        'name': 'Level',
        'min': 0,
        'max': 5,
        'default': 1,
        'language': 'en',
        'original': null,
      },
    ],
    'enabled': false,
    'values': <String, int>{},
  },
]);

Future<List<List<OptionalRule>>> _pump(
  WidgetTester tester,
  List<OptionalRule> rules, {
  bool enabled = true,
}) async {
  final changes = <List<OptionalRule>>[];
  var current = rules;
  await tester.pumpWidget(
    ProviderScope(
      child: MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => SingleChildScrollView(
              child: OptionalRulesList(
                rules: current,
                enabled: enabled,
                onChanged: (next) => setState(() {
                  changes.add(next);
                  current = next;
                }),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return changes;
}

Finder _key(String key) => find.byKey(Key(key));

void main() {
  testWidgets('renders every rule from its data, whatever its kind', (tester) async {
    await _pump(tester, _rules);
    expect(_key('optional-rule-heroic-points'), findsOneWidget);
    expect(_key('optional-rule-odd-rule'), findsOneWidget);
    expect(find.text('Heroic points'), findsOneWidget);
    expect(find.text('A kind the app does not know.'), findsOneWidget);
    expect(_key('source-chip-homebrew'), findsOneWidget);
    expect(find.text('Puntos máximos'), findsOneWidget);
    expect(find.byKey(const Key('original-name-suffix')), findsOneWidget);
    expect(find.text('Max points'), findsOneWidget);
    expect(tester.widget<Text>(_key('optional-rule-heroic-points-maxPoints-value')).data, '3');
    expect(_key('optional-rule-odd-rule-level'), findsNothing);
  });

  testWidgets('an empty list renders nothing', (tester) async {
    await _pump(tester, const []);
    expect(find.byType(Card), findsNothing);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('the switch enables a rule and shows its parameters', (tester) async {
    final changes = await _pump(tester, _rules);
    await tester.tap(_key('optional-rule-odd-rule-switch'));
    await tester.pumpAndSettle();
    expect(changes.single[1].enabled, isTrue);
    expect(changes.single[0].enabled, isTrue);
    expect(changes.single[1].toChange().toJson(), {
      'index': 'odd-rule',
      'enabled': true,
      'values': {'level': 1},
    });
    expect(tester.widget<Text>(_key('optional-rule-odd-rule-level-value')).data, '1');
  });

  testWidgets('the stepper stays within min and max', (tester) async {
    final changes = await _pump(tester, _rules);
    IconButton button(String key) => tester.widget<IconButton>(_key(key));
    const id = 'optional-rule-heroic-points-maxPoints';
    expect(button('$id-plus').onPressed, isNull);
    await tester.tap(_key('$id-minus'));
    await tester.pumpAndSettle();
    await tester.tap(_key('$id-minus'));
    await tester.pumpAndSettle();
    expect([for (final c in changes) c.first.values['maxPoints']], [2, 1]);
    expect(button('$id-minus').onPressed, isNull);
    expect(button('$id-plus').onPressed, isNotNull);
  });

  testWidgets('read-only shows the rules without letting them change', (tester) async {
    await _pump(tester, _rules, enabled: false);
    expect(tester.widget<SwitchListTile>(_key('optional-rule-odd-rule-switch')).onChanged, isNull);
    const id = 'optional-rule-heroic-points-maxPoints';
    expect(tester.widget<IconButton>(_key('$id-minus')).onPressed, isNull);
    expect(tester.widget<IconButton>(_key('$id-plus')).onPressed, isNull);
  });
}
