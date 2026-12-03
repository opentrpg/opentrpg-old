import 'package:flutter/foundation.dart';

enum AppStyleKind { notebook, signage }

enum SectionTitleCase { smallCaps, sentence }

enum UseMarkerShape { crossedBox, dot }

enum HpDisplay { boxes, bar }

enum RowIconContainer { outline, filled }

@immutable
class StyleTokens {
  const StyleTokens({
    required this.cardRadius,
    required this.controlRadius,
    required this.chipRadius,
    required this.fieldRadius,
    required this.dialogRadius,
    required this.cardFilled,
    required this.grid,
    required this.numberSize,
    required this.titleCase,
    required this.useMarker,
    required this.hpDisplay,
    required this.rowIcon,
    required this.inkPrimary,
  });

  final double cardRadius;
  final double controlRadius;
  final double chipRadius;
  final double fieldRadius;
  final double dialogRadius;
  final bool cardFilled;
  final bool grid;
  final double numberSize;
  final SectionTitleCase titleCase;
  final UseMarkerShape useMarker;
  final HpDisplay hpDisplay;
  final RowIconContainer rowIcon;
  final bool inkPrimary;

  static const gridSpacing = 16.0;
  static const gridAlpha = 0.3;
  static const hpBoxes = 20;

  static const notebook = StyleTokens(
    cardRadius: 3,
    controlRadius: 3,
    chipRadius: 3,
    fieldRadius: 3,
    dialogRadius: 8,
    cardFilled: false,
    grid: true,
    numberSize: 36,
    titleCase: SectionTitleCase.smallCaps,
    useMarker: UseMarkerShape.crossedBox,
    hpDisplay: HpDisplay.boxes,
    rowIcon: RowIconContainer.outline,
    inkPrimary: true,
  );

  static const signage = StyleTokens(
    cardRadius: 12,
    controlRadius: 10,
    chipRadius: 8,
    fieldRadius: 4,
    dialogRadius: 20,
    cardFilled: true,
    grid: false,
    numberSize: 56,
    titleCase: SectionTitleCase.sentence,
    useMarker: UseMarkerShape.dot,
    hpDisplay: HpDisplay.bar,
    rowIcon: RowIconContainer.filled,
    inkPrimary: false,
  );

  static StyleTokens of(AppStyleKind kind) => switch (kind) {
    AppStyleKind.notebook => notebook,
    AppStyleKind.signage => signage,
  };
}
