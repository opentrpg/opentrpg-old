import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/theme_helpers.dart';

ThemeData _withFrame(RowIconFrame frame) {
  final theme = AppTheme.dark();
  final style = theme.extension<AppStyle>() ?? AppStyle.standard;
  return theme.copyWith(
    extensions: [
      ...theme.extensions.values,
      style.copyWith(rowIconFrame: frame),
    ],
  );
}

BoxDecoration? _frameOf(WidgetTester tester) {
  final frame = find.byKey(const Key('row-icon-frame'));
  if (frame.evaluate().isEmpty) return null;
  return tester.widget<Container>(frame).decoration as BoxDecoration?;
}

void main() {
  testWidgets('RowIcon draws its box from the style, in one place', (tester) async {
    await tester.pumpWidget(themed(AppTheme.dark(), const RowIcon(AppIcons.itemWeapon)));
    final standard = _frameOf(tester)!;
    expect(standard.border, isNotNull);
    expect(standard.color, isNull);

    await tester.pumpWidget(
      themed(_withFrame(RowIconFrame.filled), const RowIcon(AppIcons.itemWeapon)),
    );
    await tester.pumpAndSettle();
    final filled = _frameOf(tester)!;
    expect(filled.color, isNotNull);
    expect(filled.border, isNull);

    await tester.pumpWidget(
      themed(_withFrame(RowIconFrame.none), const RowIcon(AppIcons.itemWeapon)),
    );
    await tester.pumpAndSettle();
    expect(_frameOf(tester), isNull);
    expect(find.byType(AppIcon), findsOneWidget);
  });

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
