import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/features/campaigns/data/campaign_archive_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_archive.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/campaigns/ui/campaign_archive_ui.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

/// In-memory export and import of campaign archives.
class FakeCampaignArchiveRepository implements CampaignArchiveRepository {
  FakeCampaignArchiveRepository({required this.answer, this.onImport});

  CampaignArchivePreview answer;

  /// Creates the campaign of the import (in the fake backends) and returns its id.
  final String Function()? onImport;

  final List<String> exported = [];
  final List<({String path, bool allowMissingPacks})> imported = [];
  final List<String> previewed = [];

  @override
  Future<Uint8List> export(String campaignId, {TransferProgress? onProgress}) async {
    exported.add(campaignId);
    onProgress?.call(50, 100);
    onProgress?.call(100, 100);
    return Uint8List.fromList([0x50, 0x4B, 0x03, 0x04]);
  }

  @override
  Future<CampaignArchivePreview> preview(String filePath, {TransferProgress? onProgress}) async {
    previewed.add(filePath);
    return answer;
  }

  @override
  Future<CampaignArchiveImportResult> import(
    String filePath, {
    required bool allowMissingPacks,
    TransferProgress? onProgress,
  }) async {
    imported.add((path: filePath, allowMissingPacks: allowMissingPacks));
    return CampaignArchiveImportResult(
      campaignId: onImport?.call() ?? 'c9',
      name: answer.name,
      unassignedCharacters: answer.unassignedCharacters,
      warnings: answer.warnings,
    );
  }
}

CampaignArchivePreview _preview({bool missing = true}) => CampaignArchivePreview(
  name: 'La Mina Perdida',
  systemId: 'dnd5e',
  systemName: 'Dungeons & Dragons 5e (SRD 5.1)',
  counts: const {'characters': 2, 'maps': 3, 'files': 4},
  contentPacks: [
    ArchivePackStatus(
      id: 'ecos-ejemplo',
      name: 'Ecos de Ejemplo',
      version: '3.0.0',
      state: missing ? ArchivePackState.missing : ArchivePackState.ok,
    ),
  ],
  missingPacks: missing,
  unassignedCharacters: 2,
  sizeBytes: 3 * 1024 * 1024,
  warnings: const ['Faltan paquetes de contenido: lo que eligieron aparecerá para sustituirlo.'],
);

Map<String, dynamic> _imported(String id, String name, {String? previous = 'Ana'}) => {
  ...makeCharacterJson(id: id, campaignId: 'c9', name: name, ownerUserId: null),
  'previousOwnerName': ?previous,
};

void main() {
  group('vista previa de la importación', () {
    testWidgets('muestra los recuentos y resalta en dorado los paquetes que faltan', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CampaignImportPreviewDialog(preview: _preview())),
        ),
      );

      expect(find.text('Importar «La Mina Perdida»'), findsOneWidget);
      expect(find.text('Personajes'), findsOneWidget);
      expect(find.text('Mapas'), findsOneWidget);
      expect(find.byKey(const Key('archive-count-Mapas')), findsOneWidget);
      expect(find.text('2 personajes quedarán sin asignar.'), findsOneWidget);
      expect(find.text('Falta en este servidor'), findsOneWidget);
      expect(find.byKey(const Key('archive-missing-packs')), findsOneWidget);
      expect(find.text('Importar sin esos paquetes'), findsOneWidget);
      expect(find.textContaining('Faltan paquetes de contenido'), findsOneWidget);
      // One filled button: the confirmation.
      expect(find.byType(FilledButton), findsOneWidget);
    });

    testWidgets('sin paquetes que falten se importa sin más', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: CampaignImportPreviewDialog(preview: _preview(missing: false))),
        ),
      );

      expect(find.byKey(const Key('archive-missing-packs')), findsNothing);
      expect(find.text('Instalado'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Importar'), findsOneWidget);
    });
  });

  group('importar desde Inicio', () {
    testWidgets('elige el archivo, muestra la vista previa, importa y abre Asignar personajes', (
      tester,
    ) async {
      final files = FakeFileTransfer(picked: (path: '/tmp/mina.otrpg', name: 'mina.otrpg'));
      final campaigns = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      final characters = FakeCharactersRepository(
        characters: [_imported('i1', 'Guerrera'), _imported('i2', 'Tejedora')],
      );
      final archive = FakeCampaignArchiveRepository(
        answer: _preview(),
        onImport: () {
          campaigns.campaigns.add(makeCampaign(id: 'c9', name: 'La Mina Perdida'));
          return 'c9';
        },
      );
      await pumpRealApp(
        tester,
        location: '/',
        fakes: AppFakes(campaigns: campaigns, characters: characters),
        overrides: [
          ...files.overrides,
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
        ],
      );

      await tester.tap(find.byKey(const Key('campaigns-import')));
      await tester.pumpAndSettle();
      expect(files.pickedExtensions.single, isNull);
      expect(find.byKey(const Key('campaign-import-preview')), findsOneWidget);

      await tester.tap(find.byKey(const Key('campaign-import-confirm')));
      await tester.pumpAndSettle();

      expect(archive.imported.single, (path: '/tmp/mina.otrpg', allowMissingPacks: true));
      expect(find.text('Asignar personajes'), findsOneWidget);
      expect(find.text('Guerrera'), findsOneWidget);
      expect(find.text('Antes lo llevaba Ana'), findsNWidgets(2));
    });

    testWidgets('cancelar la vista previa no importa nada', (tester) async {
      final files = FakeFileTransfer(picked: (path: '/tmp/mina.otrpg', name: 'mina.otrpg'));
      final archive = FakeCampaignArchiveRepository(answer: _preview());
      await pumpRealApp(
        tester,
        location: '/',
        overrides: [
          ...files.overrides,
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
        ],
      );

      await tester.tap(find.byKey(const Key('campaigns-import')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(archive.previewed, ['/tmp/mina.otrpg']);
      expect(archive.imported, isEmpty);
    });

    testWidgets('sin conexión no se puede importar', (tester) async {
      final archive = FakeCampaignArchiveRepository(answer: _preview());
      await pumpRealApp(
        tester,
        location: '/',
        overrides: [
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
          connectivityProvider.overrideWith(OfflineConnectivity.new),
        ],
      );

      final button = tester.widget<IconButton>(find.byKey(const Key('campaigns-import')));
      expect(button.onPressed, isNull);
      expect(find.byTooltip('You need a connection'), findsWidgets);
    });
  });

  group('asignar personajes', () {
    Future<FakeCharactersRepository> pumpAssign(WidgetTester tester, {bool offline = false}) async {
      final characters = FakeCharactersRepository(
        characters: [
          _imported('i1', 'Guerrera'),
          _imported('i2', 'Tejedora', previous: 'Bruno'),
          _imported('n1', 'Posadera', previous: null),
        ],
      );
      await pumpRealApp(
        tester,
        location: '/campaigns/c9/assign-characters',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(id: 'c9')]),
          characters: characters,
        ),
        overrides: [if (offline) connectivityProvider.overrideWith(OfflineConnectivity.new)],
      );
      return characters;
    }

    testWidgets('lista los personajes sin asignar con su antiguo jugador y asigna uno', (
      tester,
    ) async {
      final characters = await pumpAssign(tester);

      expect(find.text('Guerrera'), findsOneWidget);
      expect(find.text('Antes lo llevaba Bruno'), findsOneWidget);
      // NPCs of the source are not waiting for anyone.
      expect(find.text('Posadera'), findsNothing);

      await tester.tap(find.byKey(const Key('assign-select-i1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beto').last);
      await tester.pumpAndSettle();

      expect(characters.ownerChanges.single, (id: 'i1', ownerUserId: 'p2'));
      expect(find.byKey(const Key('assign-i1')), findsNothing);
      expect(find.text('Guerrera asignado.'), findsOneWidget);
    });

    testWidgets('se puede dejar como PNJ', (tester) async {
      final characters = await pumpAssign(tester);

      await tester.tap(find.byKey(const Key('assign-select-i2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dejar como PNJ').last);
      await tester.pumpAndSettle();

      expect(characters.ownerChanges.single, (id: 'i2', ownerUserId: null));
    });

    testWidgets('sin conexión los selectores están deshabilitados', (tester) async {
      final characters = await pumpAssign(tester, offline: true);

      final select = tester.widget<DropdownButtonFormField<String>>(
        find.byKey(const Key('assign-select-i1')),
      );
      expect(select.onChanged, isNull);
      await tester.tap(find.byKey(const Key('assign-select-i1')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(characters.ownerChanges, isEmpty);
    });
  });

  group('aviso de personajes sin asignar', () {
    testWidgets('el dueño ve cuántos faltan y el aviso abre la asignación', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c9/general',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(id: 'c9')]),
          characters: FakeCharactersRepository(
            characters: [_imported('i1', 'Guerrera'), _imported('i2', 'Tejedora')],
          ),
        ),
      );

      expect(find.text('2 personajes sin asignar'), findsOneWidget);
      await tester.tap(find.byKey(const Key('unassigned-characters-banner')));
      await tester.pumpAndSettle();
      expect(find.text('Asignar personajes'), findsOneWidget);
    });

    testWidgets('un jugador no ve el aviso', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c9/general',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(id: 'c9', myRole: CampaignRole.player)],
          ),
          characters: FakeCharactersRepository(characters: [_imported('i1', 'Guerrera')]),
        ),
      );

      expect(find.byKey(const Key('unassigned-characters-banner')), findsNothing);
    });
  });

  group('exportar desde Ajustes', () {
    testWidgets('el dueño exporta la campaña y guarda el .otrpg', (tester) async {
      final files = FakeFileTransfer();
      final archive = FakeCampaignArchiveRepository(answer: _preview());
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        overrides: [
          ...files.overrides,
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
        ],
      );
      await openGeneralSection(tester, 'settings');

      final button = find.byKey(const Key('campaign-export'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(archive.exported, ['c1']);
      expect(files.saved.single.fileName, startsWith('la-mina-perdida-'));
      expect(files.saved.single.fileName, endsWith('.otrpg'));
      expect(find.textContaining('Campaña exportada'), findsOneWidget);
    });

    testWidgets('un jugador no puede exportar', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player)],
          ),
        ),
      );
      await openGeneralSection(tester, 'settings');

      expect(find.byKey(const Key('campaign-export')), findsNothing);
    });

    testWidgets('sin conexión el botón está deshabilitado', (tester) async {
      final archive = FakeCampaignArchiveRepository(answer: _preview());
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        overrides: [
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
          connectivityProvider.overrideWith(OfflineConnectivity.new),
        ],
      );
      await openGeneralSection(tester, 'settings');

      final button = find.byKey(const Key('campaign-export'));
      await tester.ensureVisible(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(archive.exported, isEmpty);
    });
  });

  test('el nombre del archivo sale del de la campaña', () {
    expect(
      archiveFileName('Ecos del Árbol Ñandú', DateTime(2026, 11, 21)),
      'ecos-del-arbol-nandu-20261121.otrpg',
    );
    expect(archiveFileName('¡¡!!', DateTime(2026, 1, 2)), 'campana-20260102.otrpg');
    expect(formatArchiveSize(3 * 1024 * 1024), '3,0 MB');
  });
}
