import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/theme_helpers.dart';

void main() {
  testWidgets('IconLabel and IconTab put the icon before the text', (tester) async {
    await tester.pumpWidget(
      themed(
        AppTheme.dark(),
        const DefaultTabController(
          length: 1,
          child: Column(
            children: [
              IconLabel(AppIcons.damageFire, 'Fire', key: Key('label')),
              TabBar(
                tabs: [IconTab(key: Key('tab'), icon: AppIcons.dice, text: 'Rolls')],
              ),
            ],
          ),
        ),
      ),
    );
    for (final (key, text) in [('label', 'Fire'), ('tab', 'Rolls')]) {
      final icon = find.descendant(of: find.byKey(Key(key)), matching: find.byType(AppIcon));
      expect(icon, findsOneWidget);
      expect(tester.getRect(icon).right, lessThan(tester.getRect(find.text(text)).left));
    }
  });

  test('icon names are unique and every family is complete', () {
    final names = AppIcons.values.map((icon) => icon.file).toList();
    expect(names.toSet().length, names.length);
    int family(String prefix) => names
        .where((n) => n.startsWith(prefix) && n.length > prefix.length)
        .where((n) => n[prefix.length].toUpperCase() == n[prefix.length])
        .length;
    expect(
      {
        for (final f in ['condition', 'damage', 'ability', 'school', 'item', 'action', 'block'])
          f: family(f),
      },
      {
        'condition': 15,
        'damage': 13,
        'ability': 6,
        'school': 8,
        'item': 10,
        'action': 5,
        'block': 8,
      },
    );
  });
}
