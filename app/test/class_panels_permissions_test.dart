import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';

import 'helpers/catalog_fakes.dart';
import 'class_panel_renderer_fixtures.dart' show druidJson;
import 'class_panels_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  group('class colour', () {
    testWidgets('it paints the panel stripe and icons, never the primary colour', (tester) async {
      const druid = Color(0xFF89B373);
      final repo = panelsRepo(druidClasses, [druidJson()]);
      await pumpClassPanels(
        tester,
        characters: repo,
        catalog: FakeCatalogRepository(
          classList: const [ClassSummary(index: 'druid', name: 'Druid', color: druid)],
        ),
      );
      final context = tester.element(find.byKey(const Key('combat-hp')));
      final primary = Theme.of(context).colorScheme.primary;
      final accent = classAccentOf(context, druid);
      expect(accent, isNot(primary));

      final panel = find.byKey(const Key('class-panel-druid'));
      final icon = tester.widget<AppIcon>(
        find.descendant(of: panel, matching: find.byType(AppIcon)).first,
      );
      expect(icon.color, accent);
      final card = tester.widget<StyledCard>(
        find.descendant(of: panel, matching: find.byType(StyledCard)).first,
      );
      expect(card.stripe, accent);

      Color primaryAt(String key) =>
          Theme.of(tester.element(find.byKey(Key(key)))).colorScheme.primary;
      expect(primaryAt('class-panel-druid'), primary);
      expect(primaryAt('character-title'), primary);
    });
  });
}
