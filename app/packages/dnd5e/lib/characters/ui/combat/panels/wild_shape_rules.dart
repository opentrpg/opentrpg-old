import '../../../models.dart';

enum WildShapeMovement { free, noFly, none }

({double maxCr, String crText, bool fly, bool swim, WildShapeMovement movement}) wildShapeRules(
  int level, {
  bool moon = false,
}) {
  final base = level >= 8 ? 1.0 : (level >= 4 ? 0.5 : 0.25);
  final circle = !moon ? 0.0 : (level >= 6 ? (level ~/ 3).toDouble() : 1.0);
  final maxCr = circle > base ? circle : base;
  final crText = switch (maxCr) {
    0.25 => '1/4',
    0.5 => '1/2',
    _ => maxCr.toInt().toString(),
  };
  return (
    maxCr: maxCr,
    crText: crText,
    fly: level >= 8,
    swim: level >= 4,
    movement: level >= 8
        ? WildShapeMovement.free
        : level >= 4
        ? WildShapeMovement.noFly
        : WildShapeMovement.none,
  );
}

bool isCircleOfTheMoon(CharacterDetail character) => character.classes.any(
  (k) => k.classIndex == 'druid' && (k.subclassIndex ?? '').toLowerCase().contains('moon'),
);
