import 'package:material_ui/material_ui.dart';

import 'component_widgets.dart' show tonalAlpha;
import 'contrast.dart';
import 'stripe.dart';
import 'style_tokens.dart';
import 'tokens.dart';
import 'typography.dart';

export 'component_widgets.dart';

class AppComponentThemes {
  AppComponentThemes(
    this.tokens,
    this.scheme,
    this.textTheme, [
    this.fonts = AppFontSet.standard,
    this.style = StyleTokens.notebook,
  ]);

  final AppTokens tokens;
  final ColorScheme scheme;
  final TextTheme textTheme;
  final AppFontSet fonts;
  final StyleTokens style;

  TextStyle _label() => AppTypography.sans(weight: FontWeight.w600, fonts: fonts);

  static Color _firstReadable(Color background, List<Color> candidates) =>
      candidates.where((c) => contrastRatio(c, background) >= 4.5).firstOrNull ??
      bestOn(background, candidates);

  Color get hairline => tokens.rune.withValues(alpha: 0.8);

  Color get primaryFill => style.inkPrimary ? tokens.bone : tokens.ember;

  Color get onPrimaryFill => style.inkPrimary
      ? bestOn(tokens.bone, [tokens.obsidian, scheme.onPrimary])
      : scheme.onPrimary;

  RoundedRectangleBorder _control([BorderSide side = BorderSide.none]) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(style.controlRadius), side: side);

  static ShapeBorder _rounded(double radius, BorderSide side) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: side);

  CardThemeData get card => CardThemeData(
    color: style.cardFilled ? tokens.stoneRaised : Colors.transparent,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(style.cardRadius),
      side: style.cardFilled ? BorderSide.none : BorderSide(color: hairline),
    ),
  );

  AppBarTheme get appBar => AppBarTheme(
    centerTitle: true,
    backgroundColor: tokens.stoneRaised,
    foregroundColor: tokens.bone,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 21, color: tokens.bone),
    shape: Border(bottom: BorderSide(color: hairline)),
  );

  FilledButtonThemeData get filledButton => FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: primaryFill,
      foregroundColor: onPrimaryFill,
      iconColor: onPrimaryFill,
      textStyle: _label(),
      shape: _control(),
    ),
  );

  OutlinedButtonThemeData get outlinedButton => OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: tokens.bone,
      side: BorderSide(color: tokens.edge),
      textStyle: _label(),
      shape: _control(),
    ),
  );

  TextButtonThemeData get textButton => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: _firstReadable(tokens.obsidian, [tokens.ember, tokens.blood, tokens.bone]),
      textStyle: _label(),
    ),
  );

  FloatingActionButtonThemeData get floatingActionButton => FloatingActionButtonThemeData(
    backgroundColor: tokens.ember,
    foregroundColor: scheme.onPrimary,
    elevation: 3,
    focusElevation: 3,
    hoverElevation: 4,
    highlightElevation: 2,
    shape: _rounded(16, BorderSide.none),
  );

  ChipThemeData get chip => ChipThemeData(
    selectedColor: Color.alphaBlend(tokens.ember.withValues(alpha: tonalAlpha), tokens.stone),
    checkmarkColor: tokens.bone,
    side: BorderSide(color: tokens.edge),
    labelStyle: textTheme.labelLarge,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(style.chipRadius)),
  );

  SegmentedButtonThemeData get segmentedButton => SegmentedButtonThemeData(
    style: SegmentedButton.styleFrom(
      foregroundColor: tokens.bone,
      selectedForegroundColor: tokens.bone,
      selectedBackgroundColor: tokens.ember.withValues(alpha: 0.28),
      side: BorderSide(color: tokens.edge),
      textStyle: _label(),
      shape: _control(),
    ),
  );

  DividerThemeData get divider => DividerThemeData(color: tokens.rune, thickness: 1, space: 1);

  SnackBarThemeData get snackBar => SnackBarThemeData(
    backgroundColor: tokens.stoneRaised,
    contentTextStyle: AppTypography.sans(fontSize: 15, color: tokens.bone, fonts: fonts),
    actionTextColor: _firstReadable(tokens.stoneRaised, [tokens.ember, tokens.bone]),
    shape: StripeBorder(
      stripe: tokens.ember,
      side: BorderSide(color: hairline),
    ),
  );

  DialogThemeData get dialog => DialogThemeData(
    backgroundColor: tokens.stone,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: textTheme.titleLarge?.copyWith(color: tokens.bone),
    shape: _rounded(style.dialogRadius, BorderSide(color: hairline)),
  );

  BottomSheetThemeData get bottomSheet => BottomSheetThemeData(
    backgroundColor: tokens.stone,
    surfaceTintColor: Colors.transparent,
    modalBackgroundColor: tokens.stone,
  );

  PopupMenuThemeData get popupMenu => PopupMenuThemeData(
    color: tokens.stoneRaised,
    surfaceTintColor: Colors.transparent,
    textStyle: textTheme.bodyLarge,
    shape: _control(BorderSide(color: hairline)),
  );

  InputDecorationThemeData get input => InputDecorationThemeData(
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(style.fieldRadius)),
  );
}
