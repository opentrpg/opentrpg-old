import 'package:material_ui/material_ui.dart';

import 'components.dart';
import 'contrast.dart';
import 'typography.dart';

extension AppNavigationThemes on AppComponentThemes {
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
    dividerColor: hairline,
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
}
