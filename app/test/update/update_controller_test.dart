import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/update/auto_update_check.dart';
import 'package:opentrpg_core/core/update/update_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fakes.dart';
import 'update_fakes.dart';

void main() {
  late SharedPreferences prefs;
  late DateTime now;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    now = DateTime(2026, 11, 29, 12);
  });

  ProviderContainer open(FakeReleasesRepository repository, {String? installed = '0.3.0'}) {
    final container = ProviderContainer(
      overrides: updateOverrides(repository, installed: installed, prefs: prefs, clock: () => now),
    );
    addTearDown(container.dispose);
    return container;
  }

  test('hay actualización cuando la versión publicada es mayor', () async {
    final container = open(FakeReleasesRepository(fakeRelease(version: '0.4.0')));
    expect(
      await container.read(updateControllerProvider.notifier).check(),
      UpdateCheckOutcome.available,
    );
    expect(container.read(updateControllerProvider)!.version, '0.4.0');
  });

  test('no la hay con la misma versión, una anterior o ninguna', () async {
    final repository = FakeReleasesRepository(fakeRelease(version: '0.3.0'));
    final container = open(repository);
    final controller = container.read(updateControllerProvider.notifier);

    expect(await controller.check(), UpdateCheckOutcome.upToDate);
    repository.release = fakeRelease(version: '0.2.53');
    expect(await controller.check(force: true), UpdateCheckOutcome.upToDate);
    repository.release = null;
    expect(await controller.check(force: true), UpdateCheckOutcome.upToDate);
    expect(container.read(updateControllerProvider), isNull);
  });

  test('comprueba como mucho una vez al día salvo si se fuerza', () async {
    final repository = FakeReleasesRepository(fakeRelease(version: '0.3.0'));
    final controller = open(repository).read(updateControllerProvider.notifier);

    await controller.check();
    now = now.add(const Duration(hours: 5));
    expect(await controller.check(), UpdateCheckOutcome.skipped);
    expect(repository.calls, 1);

    expect(await controller.check(force: true), UpdateCheckOutcome.upToDate);
    expect(repository.calls, 2);

    now = now.add(const Duration(days: 1));
    await controller.check();
    expect(repository.calls, 3);
  });

  test('sin red falla en silencio y no cuenta como comprobado', () async {
    final repository = FakeReleasesRepository()..error = dioError(null);
    final container = open(repository);

    expect(
      await container.read(updateControllerProvider.notifier).check(),
      UpdateCheckOutcome.failed,
    );
    expect(prefs.getInt(UpdateController.lastCheckKey), isNull);
    expect(container.read(updateControllerProvider), isNull);
  });

  test('sin versión instalada conocida no consulta', () async {
    final repository = FakeReleasesRepository(fakeRelease());
    final container = open(repository, installed: null);
    expect(
      await container.read(updateControllerProvider.notifier).check(force: true),
      UpdateCheckOutcome.skipped,
    );
    expect(repository.calls, 0);
  });

  test('el aviso al abrir empieza apagado y se recuerda', () async {
    final container = ProviderContainer(
      overrides: [localPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);

    expect(container.read(autoUpdateCheckProvider), isFalse);
    await container.read(autoUpdateCheckProvider.notifier).set(true);
    expect(container.read(autoUpdateCheckProvider), isTrue);
    expect(prefs.getBool(AutoUpdateCheck.key), isTrue);
  });
}
