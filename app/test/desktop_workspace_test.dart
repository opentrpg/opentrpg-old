import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The tabs of the desktop (fase 46): what each action leaves and what is
/// kept for the next start.
void main() {
  late SharedPreferences prefs;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
  });

  ProviderContainer container() {
    final c = ProviderContainer(
      overrides: [localPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(c.dispose);
    return c;
  }

  List<String> locations(DesktopWorkspaceState s) => [for (final t in s.tabs) t.location];

  test('empieza con una pestaña en la ubicación inicial', () {
    final c = container();
    final state = c.read(desktopWorkspaceProvider('u1'));
    expect(locations(state), [AppRoutes.home]);
    expect(state.active, 0);
  });

  test('abrir, cerrar y cerrar las demás dejan la pestaña correcta delante', () {
    final c = container();
    final w = c.read(desktopWorkspaceProvider('u1').notifier);
    w.open('/dice');
    w.open('/campaigns/c1/dm');
    var s = c.read(desktopWorkspaceProvider('u1'));
    expect(locations(s), ['/', '/dice', '/campaigns/c1/dm']);
    expect(s.active, 2);
    expect(s.campaignId, 'c1');

    // Closing the one in front brings the one on its left (it was the last).
    w.close(s.current.id);
    s = c.read(desktopWorkspaceProvider('u1'));
    expect(locations(s), ['/', '/dice']);
    expect(s.active, 1);
    // The sidebar keeps the last campaign.
    expect(s.campaignId, 'c1');

    w.activate(0);
    w.close(c.read(desktopWorkspaceProvider('u1')).tabs[1].id);
    expect(c.read(desktopWorkspaceProvider('u1')).active, 0);

    w.open('/compendium');
    w.closeOthers(c.read(desktopWorkspaceProvider('u1')).tabs[0].id);
    s = c.read(desktopWorkspaceProvider('u1'));
    expect(locations(s), ['/']);
    expect(s.active, 0);
  });

  test('se guardan para la próxima vez, cada usuario las suyas', () {
    final c = container();
    final w = c.read(desktopWorkspaceProvider('u1').notifier);
    w.moved(c.read(desktopWorkspaceProvider('u1')).current.id, '/compendium');
    w.open('/');
    w.toggleSidebar();

    final saved = jsonDecode(prefs.getString(desktopWorkspaceKey('u1'))!) as Map<String, Object?>;
    expect(saved['tabs'], ['/compendium', '/']);
    expect(saved['active'], 1);
    expect(saved['collapsed'], isTrue);

    final again = container();
    final restored = again.read(desktopWorkspaceProvider('u1'));
    expect(locations(restored), ['/compendium', '/']);
    expect(restored.active, 1);
    expect(restored.collapsed, isTrue);
    expect(locations(again.read(desktopWorkspaceProvider('u2'))), [AppRoutes.home]);
  });

  test('reordenar mantiene delante la misma pestaña', () {
    final c = container();
    final w = c.read(desktopWorkspaceProvider('u1').notifier);
    w.open('/dice');
    w.open('/compendium');
    w.activate(0);
    w.reorder(0, 2);
    final s = c.read(desktopWorkspaceProvider('u1'));
    expect(locations(s), ['/dice', '/compendium', '/']);
    expect(s.current.location, '/');
  });
}
