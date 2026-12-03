import 'package:dio/dio.dart';
import 'package:opentrpg_core/features/admin/data/content_packs_repository.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack_report.dart';
import 'package:opentrpg_core/features/content_packs/data/campaign_content_packs_repository.dart';
import 'package:opentrpg_core/features/content_packs/domain/campaign_content_pack.dart';

ContentPack makeContentPack({
  String id = 'reinos-ejemplo',
  String name = 'Reinos de Ejemplo',
  String version = '1.0.0',
  Map<String, int> counts = const {'subclasses': 1, 'items': 2, 'spells': 1, 'races': 0},
  String systemId = 'dnd5e',
  int formatVersion = 1,
  bool isBase = false,
  List<String> requires = const [],
  String? edition,
  DateTime? releasedOn,
}) => ContentPack(
  id: id,
  name: name,
  version: version,
  systemId: systemId,
  formatVersion: formatVersion,
  isBase: isBase,
  requires: requires,
  importedAt: DateTime.utc(2026, 3, 14, 12),
  counts: counts,
  edition: edition,
  releasedOn: releasedOn,
);

DioException contentPackInvalid(List<String> errors, {String? detail}) {
  final options = RequestOptions(path: '/api/v1/admin/content-packs');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: 400,
      data: {
        'title': 'El paquete de contenido no es válido.',
        'detail': detail ?? 'El paquete de contenido tiene ${errors.length} errores.',
        'errors': errors,
      },
    ),
  );
}

class FakeContentPacksRepository implements ContentPacksRepository {
  FakeContentPacksRepository(List<ContentPack> packs) : packs = [...packs];

  final List<ContentPack> packs;
  final List<({String path, String name})> imported = [];
  final List<String> deleted = [];
  final List<String> previewed = [];
  final List<bool> confirms = [];

  Object? importError;

  ContentPackReport? report;

  Object? deleteError;

  @override
  Future<List<ContentPack>> list() async => [...packs];

  @override
  Future<ContentPackReport> preview({
    required String filePath,
    required String fileName,
    void Function(int sent, int total)? onProgress,
  }) async {
    if (importError != null) throw importError!;
    previewed.add(fileName);
    final id = fileName.replaceAll('.json', '');
    final installed = packs.where((p) => p.id == id).firstOrNull;
    return report ??
        ContentPackReport(
          packId: id,
          name: installed?.name ?? id,
          version: '1.0.0',
          previousVersion: installed?.version,
        );
  }

  @override
  Future<ContentPackImportResult> import({
    required String filePath,
    required String fileName,
    bool confirm = false,
    void Function(int sent, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    if (importError != null) throw importError!;
    imported.add((path: filePath, name: fileName));
    confirms.add(confirm);
    onProgress?.call(10, 10);
    final id = fileName.replaceAll('.json', '');
    final pack = makeContentPack(id: id, name: 'Paquete $id', counts: const {'items': 3});
    packs
      ..removeWhere((p) => p.id == id)
      ..add(pack);
    return ContentPackImportResult(
      id: pack.id,
      name: pack.name,
      version: pack.version,
      counts: pack.counts,
    );
  }

  @override
  Future<void> delete(String id) async {
    if (deleteError != null) throw deleteError!;
    deleted.add(id);
    packs.removeWhere((p) => p.id == id);
  }
}

Future<PickedPackFile?> Function() fakePackPicker(PickedPackFile? file) =>
    () async => file;

const srdCampaignPack = CampaignContentPack(
  id: 'srd',
  name: 'SRD 5.1',
  version: '5.1',
  isBase: true,
  enabled: true,
);

DioException campaignPacksInvalid(String code, String detail) {
  final options = RequestOptions(path: '/api/v1/campaigns/c1/content-packs');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: 400,
      data: {'title': 'La solicitud no es válida.', 'detail': detail, 'code': code},
    ),
  );
}

class FakeCampaignContentPacksRepository implements CampaignContentPacksRepository {
  FakeCampaignContentPacksRepository({
    this.packs = const [srdCampaignPack],
    Map<String, Set<String>>? enabled,
  }) : enabled = enabled ?? {};

  final List<CampaignContentPack> packs;
  final Map<String, Set<String>> enabled;

  final List<({String campaignId, Set<String> packIds})> saved = [];
  int lists = 0;

  Object? saveError;

  List<CampaignContentPack> _of(String campaignId) {
    final on = enabled[campaignId] ?? const <String>{};
    return [
      for (final p in packs)
        CampaignContentPack(
          id: p.id,
          name: p.name,
          version: p.version,
          isBase: p.isBase,
          enabled: p.isBase || on.contains(p.id),
          requires: p.requires,
        ),
    ];
  }

  @override
  Future<List<CampaignContentPack>> list(String campaignId) async {
    lists++;
    return _of(campaignId);
  }

  @override
  Future<List<CampaignContentPack>> setEnabled(String campaignId, Iterable<String> packIds) async {
    final ids = packIds.toSet();
    saved.add((campaignId: campaignId, packIds: ids));
    if (saveError != null) throw saveError!;
    final base = {
      for (final p in packs)
        if (p.isBase) p.id,
    };
    enabled[campaignId] = ids.difference(base);
    return _of(campaignId);
  }
}
