import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/class_theme.dart';

import 'helpers/combat_tabs.dart';
import 'class_panel_renderer_fixtures.dart' show druidJson;
import 'class_panels_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  group('permissions and accent', () {
    testWidgets('whoever is neither owner nor DM sees the panel without being able to spend', (
      tester,
    ) async {
      final repo = repoClassPanels(
        'bard',
        5,
        ownerUserId: 'p2',
        resources: [resourceClassPanels('k1', 'bardic-inspiration', 'Bardic Inspiration', 3)],
      );
      await pumpClassPanels(tester, characters: repo);
      expect(enabledClassPanels(tester, 'bard-inspire'), isFalse);
      await openCombatSection(tester, 'resources');
      await tapClassPanels(tester, 'resource-k1-pips');
      expect(repo.resourceSpends, isEmpty);
    });
    testWidgets('header and panel carry the class accent; the life band, the resin', (
      tester,
    ) async {
      final repo = panelsRepo(druidClasses, [druidJson()]);
      await pumpClassPanels(tester, characters: repo);
      Color primaryAt(String key) =>
          Theme.of(tester.element(find.byKey(Key(key)))).colorScheme.primary;
      final accent = classAccentOf(tester.element(find.byKey(const Key('combat-hp'))), 'druid');
      expect(primaryAt('class-panel-druid'), accent);
      expect(primaryAt('combat-hp'), isNot(accent));
      expect(primaryAt('character-title'), accent);
      expect(primaryAt('character-headline'), accent);
      await openCombatSection(tester, 'status');
      expect(primaryAt('combat-ac'), isNot(accent));
    });
  });
}
