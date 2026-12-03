import '../../../core/content/content_visibility.dart';
import '../../../core/files/stored_file.dart';
import 'json_text.dart';
import 'pin_models.dart';

class MapSummary {
  const MapSummary({
    required this.id,
    required this.campaignId,
    required this.name,
    required this.fileId,
    required this.url,
    required this.widthPx,
    required this.heightPx,
    required this.visibility,
    this.sortOrder = 0,
    this.fogVersion,
  });

  factory MapSummary.fromJson(Map<String, dynamic> json) {
    final fileId = json['fileId'] as String? ?? '';
    return MapSummary(
      id: json['id'] as String,
      campaignId: json['campaignId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      fileId: fileId,
      url: textOrNull(json['url']) ?? filePath(fileId),
      widthPx: (json['widthPx'] as num?)?.toInt() ?? 0,
      heightPx: (json['heightPx'] as num?)?.toInt() ?? 0,
      visibility: ContentVisibility.fromApi(json['visibility']),
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      fogVersion: (json['fogVersion'] as num?)?.toInt(),
    );
  }

  final String id;
  final String campaignId;
  final String name;
  final String fileId;

  final String url;
  final int widthPx;
  final int heightPx;
  final ContentVisibility visibility;
  final int sortOrder;

  final int? fogVersion;

  bool get hasFog => fogVersion != null;

  double get aspectRatio => widthPx > 0 && heightPx > 0 ? widthPx / heightPx : 1;
}

class MapDetail extends MapSummary {
  const MapDetail({
    required super.id,
    required super.campaignId,
    required super.name,
    required super.fileId,
    required super.url,
    required super.widthPx,
    required super.heightPx,
    required super.visibility,
    super.sortOrder,
    super.fogVersion,
    this.pins = const [],
  });

  factory MapDetail.fromJson(Map<String, dynamic> json) {
    final summary = MapSummary.fromJson(json);
    final pins = json['pins'];
    return MapDetail(
      id: summary.id,
      campaignId: summary.campaignId,
      name: summary.name,
      fileId: summary.fileId,
      url: summary.url,
      widthPx: summary.widthPx,
      heightPx: summary.heightPx,
      visibility: summary.visibility,
      sortOrder: summary.sortOrder,
      fogVersion: summary.fogVersion,
      pins: [
        if (pins is List)
          for (final p in pins)
            if (p is Map) MapPin.fromJson(Map<String, dynamic>.from(p)),
      ],
    );
  }

  final List<MapPin> pins;

  MapDetail withPins(List<MapPin> pins) => MapDetail(
    id: id,
    campaignId: campaignId,
    name: name,
    fileId: fileId,
    url: url,
    widthPx: widthPx,
    heightPx: heightPx,
    visibility: visibility,
    sortOrder: sortOrder,
    fogVersion: fogVersion,
    pins: pins,
  );

  MapDetail copyWithFogVersion(int? version) => MapDetail(
    id: id,
    campaignId: campaignId,
    name: name,
    fileId: fileId,
    url: url,
    widthPx: widthPx,
    heightPx: heightPx,
    visibility: visibility,
    sortOrder: sortOrder,
    fogVersion: version,
    pins: pins,
  );
}
