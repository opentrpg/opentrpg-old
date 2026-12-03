import 'dart:typed_data';

import 'package:opentrpg_core/features/campaigns/data/campaign_archive_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_archive.dart';

import 'character_fakes.dart';

class FakeCampaignArchiveRepository implements CampaignArchiveRepository {
  FakeCampaignArchiveRepository({required this.answer, this.onImport});

  CampaignArchivePreview answer;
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

CampaignArchivePreview archivePreview({bool missing = true}) => CampaignArchivePreview(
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

Map<String, dynamic> importedCharacterJson(String id, String name, {String? previous = 'Ana'}) => {
  ...makeCharacterJson(id: id, campaignId: 'c9', name: name, ownerUserId: null),
  'previousOwnerName': ?previous,
};
