import 'package:material_ui/material_ui.dart';

import '../../../core/content/content_visibility.dart';
import '../../../l10n/core_localizations.dart';
import 'json_text.dart';

enum PinIcon {
  place('place', Icons.place),
  city('city', Icons.location_city),
  dungeon('dungeon', Icons.castle),
  quest('quest', Icons.flag),
  npc('npc', Icons.person_pin_circle),
  danger('danger', Icons.warning_amber),
  custom('custom', Icons.push_pin);

  const PinIcon(this.apiValue, this.icon);

  final String apiValue;
  final IconData icon;

  String labelIn(CoreLocalizations l10n) => switch (this) {
    place => l10n.mapsPinIconPlace,
    city => l10n.mapsPinIconCity,
    dungeon => l10n.mapsPinIconDungeon,
    quest => l10n.mapsPinIconQuest,
    npc => l10n.mapsPinIconNpc,
    danger => l10n.mapsPinIconDanger,
    custom => l10n.mapsPinIconCustom,
  };

  static PinIcon fromApi(Object? value) =>
      PinIcon.values.firstWhere((i) => i.apiValue == value, orElse: () => PinIcon.custom);
}

const pinColors = <String>[
  '#D32F2F',
  '#F57C00',
  '#FBC02D',
  '#388E3C',
  '#1976D2',
  '#7B1FA2',
  '#5D4037',
  '#212121',
];

Color? parsePinColor(String? hex) {
  if (hex == null) return null;
  final match = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(hex);
  if (match == null) return null;
  return Color(0xFF000000 | int.parse(match.group(1)!, radix: 16));
}

class MapPin {
  const MapPin({
    required this.id,
    required this.mapId,
    required this.x,
    required this.y,
    required this.title,
    required this.icon,
    required this.visibility,
    this.note,
    this.color,
    this.loreEntryId,
    this.labelOffsetX,
    this.labelOffsetY,
    this.linkedMapId,
  });

  factory MapPin.fromJson(Map<String, dynamic> json) => MapPin(
    id: json['id'] as String,
    mapId: json['mapId'] as String? ?? '',
    x: (json['x'] as num?)?.toDouble() ?? 0,
    y: (json['y'] as num?)?.toDouble() ?? 0,
    title: json['title'] as String? ?? '',
    note: textOrNull(json['note']),
    icon: PinIcon.fromApi(json['icon']),
    color: textOrNull(json['color']),
    loreEntryId: textOrNull(json['loreEntryId']),
    visibility: ContentVisibility.fromApi(json['visibility']),
    labelOffsetX: (json['labelOffsetX'] as num?)?.toDouble(),
    labelOffsetY: (json['labelOffsetY'] as num?)?.toDouble(),
    linkedMapId: textOrNull(json['linkedMapId']),
  );

  final String id;
  final String mapId;

  final double x;
  final double y;
  final String title;
  final String? note;
  final PinIcon icon;
  final String? color;
  final String? loreEntryId;
  final ContentVisibility visibility;

  final double? labelOffsetX;
  final double? labelOffsetY;

  final String? linkedMapId;

  bool get hasCustomLabelPosition => labelOffsetX != null || labelOffsetY != null;

  MapPin copyWith({double? x, double? y}) => MapPin(
    id: id,
    mapId: mapId,
    x: x ?? this.x,
    y: y ?? this.y,
    title: title,
    note: note,
    icon: icon,
    color: color,
    loreEntryId: loreEntryId,
    visibility: visibility,
    labelOffsetX: labelOffsetX,
    labelOffsetY: labelOffsetY,
    linkedMapId: linkedMapId,
  );
}

class PinDraft {
  const PinDraft({
    required this.title,
    required this.icon,
    required this.visibility,
    this.note = '',
    this.color,
    this.loreEntryId,
    this.linkedMapId,
  });

  factory PinDraft.of(MapPin pin) => PinDraft(
    title: pin.title,
    note: pin.note ?? '',
    icon: pin.icon,
    color: pin.color,
    loreEntryId: pin.loreEntryId,
    linkedMapId: pin.linkedMapId,
    visibility: pin.visibility,
  );

  final String title;
  final String note;
  final PinIcon icon;
  final String? color;
  final String? loreEntryId;

  final String? linkedMapId;
  final ContentVisibility visibility;

  Map<String, dynamic> toJson() => {
    'title': title,
    'note': note,
    'icon': icon.apiValue,
    'color': color,
    'loreEntryId': loreEntryId,
    'linkedMapId': linkedMapId,
    'visibility': visibility.apiValue,
  };
}
