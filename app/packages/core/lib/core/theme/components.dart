import 'package:material_ui/material_ui.dart';

import 'component_widgets.dart' show tonalAlpha;
import 'contrast.dart';
import 'stripe.dart';
import 'tokens.dart';
import 'typography.dart';

export 'component_widgets.dart';

class AppComponentThemes {
  AppComponentThemes(this.tokens, this.scheme, this.textTheme, [this.fonts = AppFontSet.standard]);

  final AppTokens tokens;
  final ColorScheme scheme;
  final TextTheme textTheme;
  final AppFontSet fonts;

  TextStyle _label() => AppTypography.sans(weight: FontWeight.w600, fonts: fonts);

  static Color _firstReadable(Color background, List<Color> candidates) =>
      candidates.where((c) => contrastRatio(c, background) >= 4.5).firstOrNull ??
      bestOn(background, candidates);

  Color get _hairline => tokens.rune.withValues(alpha: 0.8);

  static const _radius = 12.0;

  static ShapeBorder _rounded(double radius, BorderSide side) =>
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius), side: side);

  CardThemeData get card => CardThemeData(
    color: tokens.stone,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
      side: BorderSide(color: _hairline),
    ),
  );

  AppBarTheme get appBar => AppBarTheme(
    centerTitle: true,
    backgroundColor: tokens.stoneRaised,
    foregroundColor: tokens.bone,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    titleTextStyle: textTheme.titleLarge?.copyWith(fontSize: 21, color: tokens.bone),
    shape: Border(bottom: BorderSide(color: _hairline)),
  );

  FilledButtonThemeData get filledButton => FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: tokens.ember,
      foregroundColor: scheme.onPrimary,
      textStyle: _label(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  OutlinedButtonThemeData get outlinedButton => OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: tokens.bone,
      side: BorderSide(color: tokens.edge),
      textStyle: _label(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

  TabBarThemeData get tabBar => TabBarThemeData(
    indicator: UnderlineTabIndicator(
      borderSide: BorderSide(color: tokens.ember, width: 3),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
    ),
    indicatorSize: TabBarIndicatorSize.label,
    labelColor: tokens.bone,
    unselectedLabelColor: tokens.boneMuted,
    labelStyle: AppTypography.sans(weight: FontWeight.w700, fontSize: 15, fonts: fonts),
    unselectedLabelStyle: AppTypography.sans(weight: FontWeight.w600, fontSize: 15, fonts: fonts),
    dividerColor: _hairline,
  );

  ChipThemeData get chip => ChipThemeData(
    selectedColor: Color.alphaBlend(tokens.ember.withValues(alpha: tonalAlpha), tokens.stone),
    checkmarkColor: tokens.bone,
    side: BorderSide(color: tokens.edge),
    labelStyle: textTheme.labelLarge,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  NavigationBarThemeData get navigationBar => NavigationBarThemeData(
    backgroundColor: tokens.stoneRaised,
    surfaceTintColor: Colors.transparent,
    indicatorColor: tokens.ember.withValues(alpha: 0.28),
    labelTextStyle: WidgetStatePropertyAll(
      AppTypography.sans(weight: FontWeight.w600, color: tokens.bone, fontSize: 12, fonts: fonts),
    ),
  );

  NavigationRailThemeData get navigationRail => NavigationRailThemeData(
    backgroundColor: tokens.stoneRaised,
    indicatorColor: tokens.ember.withValues(alpha: 0.28),
    selectedIconTheme: IconThemeData(color: tokens.bone),
    unselectedIconTheme: IconThemeData(color: tokens.boneMuted),
    selectedLabelTextStyle: AppTypography.sans(
      weight: FontWeight.w700,
      color: tokens.bone,
      fontSize: 12,
      fonts: fonts,
    ),
    unselectedLabelTextStyle: AppTypography.sans(
      weight: FontWeight.w600,
      color: tokens.boneMuted,
      fontSize: 12,
      fonts: fonts,
    ),
    labelType: NavigationRailLabelType.all,
  );

  SegmentedButtonThemeData get segmentedButton => SegmentedButtonThemeData(
    style: SegmentedButton.styleFrom(
      foregroundColor: tokens.bone,
      selectedForegroundColor: tokens.bone,
      selectedBackgroundColor: tokens.ember.withValues(alpha: 0.28),
      side: BorderSide(color: tokens.edge),
      textStyle: _label(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  ProgressIndicatorThemeData get progress => ProgressIndicatorThemeData(
    color: tokens.ember,
    linearTrackColor: tokens.stoneRaised,
    circularTrackColor: tokens.stoneRaised,
  );

  BadgeThemeData get badge => BadgeThemeData(
    backgroundColor: tokens.oldGold,
    textColor: bestOn(tokens.oldGold, [tokens.obsidian, tokens.bone, Colors.black, Colors.white]),
    textStyle: AppTypography.sans(weight: FontWeight.w700, fontSize: 11, fonts: fonts),
  );

  DividerThemeData get divider => DividerThemeData(color: tokens.rune, thickness: 1, space: 1);

  SnackBarThemeData get snackBar => SnackBarThemeData(
    backgroundColor: tokens.stoneRaised,
    contentTextStyle: AppTypography.sans(fontSize: 15, color: tokens.bone, fonts: fonts),
    actionTextColor: _firstReadable(tokens.stoneRaised, [tokens.ember, tokens.bone]),
    shape: StripeBorder(
      stripe: tokens.ember,
      side: BorderSide(color: _hairline),
    ),
  );

  DialogThemeData get dialog => DialogThemeData(
    backgroundColor: tokens.stone,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: textTheme.titleLarge?.copyWith(color: tokens.bone),
    shape: _rounded(20, BorderSide(color: _hairline)),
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
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: _hairline),
    ),
  );
}
