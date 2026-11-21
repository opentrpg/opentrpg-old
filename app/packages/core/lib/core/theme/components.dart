import 'package:flutter/material.dart';

import 'contrast.dart';
import 'textures.dart';
import 'tokens.dart';
import 'typography.dart';

/// Component themes built from the [AppTokens] of one brightness.
class AppComponentThemes {
  AppComponentThemes(this.tokens, this.scheme, this.textTheme, [this.fonts = AppFontSet.standard]);

  final AppTokens tokens;
  final ColorScheme scheme;
  final TextTheme textTheme;
  final AppFontSet fonts;

  TextStyle _label() => AppTypography.sans(weight: FontWeight.w600, fonts: fonts);

  /// First of [candidates] that reads (WCAG AA) on [background], else the
  /// most readable of them.
  static Color _firstReadable(Color background, List<Color> candidates) =>
      candidates.where((c) => contrastRatio(c, background) >= 4.5).firstOrNull ??
      bestOn(background, candidates);

  /// Hairline of cards, bars and menus: the set's line colour, never gold
  /// (gold is reserved for a turn or what everyone sees).
  Color get _hairline => tokens.rune.withValues(alpha: 0.8);

  /// Corner of cards and sheets: polished resin, not carved stone.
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
      side: BorderSide(color: tokens.boneMuted.withValues(alpha: 0.55)),
      textStyle: _label(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  TextButtonThemeData get textButton => TextButtonThemeData(
    // The primary when it reads on the page (ember on obsidian); otherwise
    // blood (ember is too light on bone) or the text colour.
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
    // Tabs are controls: the reading face, not the display one.
    labelStyle: AppTypography.sans(weight: FontWeight.w700, fontSize: 15, fonts: fonts),
    unselectedLabelStyle: AppTypography.sans(weight: FontWeight.w600, fontSize: 15, fonts: fonts),
    dividerColor: _hairline,
  );

  ChipThemeData get chip => ChipThemeData(
    // Selected filters take the set's resin, never the gold of the secondary
    // colour (gold is reserved for a turn or a pending decision).
    selectedColor: Color.alphaBlend(tokens.ember.withValues(alpha: 0.28), tokens.stone),
    checkmarkColor: tokens.bone,
    side: BorderSide(color: tokens.rune),
    labelStyle: textTheme.labelLarge,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  );

  NavigationBarThemeData get navigationBar => NavigationBarThemeData(
    backgroundColor: tokens.stoneRaised,
    surfaceTintColor: Colors.transparent,
    indicatorColor: tokens.ember.withValues(alpha: 0.28),
    // 12 px, Material's size for these labels: five of them fit in 400 dp
    // up to the bar's text scale cap (navigationBarMaxTextScale).
    labelTextStyle: WidgetStatePropertyAll(
      AppTypography.sans(weight: FontWeight.w600, color: tokens.bone, fontSize: 12, fonts: fonts),
    ),
  );

  /// The rail that replaces the [navigationBar] from 840 dp wide
  /// (`AdaptiveScaffold`): the same surface, indicator and labels.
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
      side: BorderSide(color: tokens.rune),
      textStyle: _label(),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
  );

  ProgressIndicatorThemeData get progress => ProgressIndicatorThemeData(
    color: tokens.ember,
    linearTrackColor: tokens.stoneRaised,
    circularTrackColor: tokens.stoneRaised,
  );

  /// Count badges (unread messages, requests to approve, invitations) say
  /// that something waits for your decision: the gold, with the text that
  /// reads on it (WCAG AA). Every badge sits under a `ReservedGold`.
  BadgeThemeData get badge => BadgeThemeData(
    backgroundColor: tokens.oldGold,
    textColor: bestOn(tokens.oldGold, [tokens.obsidian, tokens.bone, Colors.black, Colors.white]),
    textStyle: AppTypography.sans(weight: FontWeight.w700, fontSize: 11, fonts: fonts),
  );

  DividerThemeData get divider => DividerThemeData(color: tokens.rune, thickness: 1, space: 1);

  SnackBarThemeData get snackBar => SnackBarThemeData(
    backgroundColor: tokens.bone,
    contentTextStyle: AppTypography.sans(fontSize: 15, color: tokens.obsidian, fonts: fonts),
    // The snack bar is inverted (text colour as background).
    actionTextColor: _firstReadable(tokens.bone, [tokens.blood, tokens.obsidian]),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

/// Share of the tone in the fill of a tonal button on dark cards.
const tonalAlphaDark = 0.24;

/// Share of the tone on light cards: a light tint of a dark tone over a
/// tinted card reads as grey (a disabled button), so it takes more of the
/// tone, laid over a neutral of the card's lightness.
const tonalAlphaLight = 0.40;

/// Fill and text of a tonal button in [tone] on the cards of [tokens]. Dark:
/// the tone blended into [AppTokens.stone] ([tonalAlphaDark]). Light: the
/// tone ([tonalAlphaLight]) over a grey as light as the card, so it keeps its
/// hue (green for healing, red for damage). The text reads on it (WCAG AA).
({Color background, Color foreground}) tonalButtonColors(
  AppTokens tokens,
  Brightness brightness, {
  Color? tone,
}) {
  final color = tone ?? tokens.ember;
  final background = brightness == Brightness.light
      ? Color.alphaBlend(
          color.withValues(alpha: tonalAlphaLight),
          HSLColor.fromColor(tokens.stone).withSaturation(0).toColor(),
        )
      : Color.alphaBlend(color.withValues(alpha: tonalAlphaDark), tokens.stone);
  final text = bestOn(background, [tokens.bone, tokens.obsidian]);
  final foreground = tone == null ? text : readableOn(tone, [background], toward: text);
  return (background: background, foreground: foreground);
}

/// Style of a tonal button ([FilledButton.tonal]): [tone] (the primary
/// action, [AppTokens.ember], by default) blended into the card, with text
/// that reads on it (WCAG AA). The theme paints every [FilledButton] in the
/// primary action, the tonal ones included, so a tonal button passes this
/// style to read as the secondary action it is: one filled button per card,
/// the rest tonal. Merge it with any other style the button needs.
ButtonStyle tonalButtonStyle(BuildContext context, {Color? tone}) {
  final tokens = context.tokens;
  final colors = tonalButtonColors(tokens, Theme.of(context).brightness, tone: tone);
  final background = colors.background;
  final foreground = colors.foreground;
  return FilledButton.styleFrom(
    backgroundColor: background,
    foregroundColor: foreground,
    iconColor: foreground,
    disabledBackgroundColor: tokens.bone.withValues(alpha: 0.12),
    disabledForegroundColor: tokens.bone.withValues(alpha: 0.38),
    disabledIconColor: tokens.bone.withValues(alpha: 0.38),
  );
}

/// Largest text scale of the bottom navigation bars: at 1.3x their labels
/// break into two lines on a phone (400 dp), so the bars clamp it with
/// [MediaQuery.withClampedTextScaling]; the rest of the screen keeps the
/// system's scale.
const navigationBarMaxTextScale = 1.15;

/// Text of the selected value and the menu of a [DropdownButtonFormField] or
/// [DropdownButton]: they default to `titleMedium`, the title face (Cinzel),
/// and Flutter offers no theme for it, so every dropdown passes this body
/// style (The Controls-Read Rule).
TextStyle? controlTextStyle(BuildContext context) => Theme.of(context).textTheme.bodyLarge;

/// Title of an option to pick (a race, a class, an archetype, an equipment
/// choice): the body face at 700 and the `bodyLarge` size, never the title
/// face, because the option is a control (The Controls-Read Rule).
TextStyle optionTitleStyle(BuildContext context) {
  final body = Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
  return body.merge(
    AppTypography.sans(weight: FontWeight.w700).copyWith(fontFamily: body.fontFamily),
  );
}

/// Default surface for content: a [RuneCard] (a [AppTokens.stone] fill with
/// a hairline in [AppTokens.rune]). Kept under its previous name so existing
/// screens adopt the skin.
class ParchmentCard extends StatelessWidget {
  const ParchmentCard({super.key, required this.child, this.margin, this.padding, this.onTap});

  final Widget child;

  /// Defaults to the card theme's margin.
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      RuneCard(margin: margin, padding: padding, onTap: onTap, child: child);
}

/// Raised card for secondary content: a [AppTokens.stoneRaised] fill with a
/// hairline in [AppTokens.rune].
class StoneCard extends StatelessWidget {
  const StoneCard({super.key, required this.child, this.margin, this.padding, this.onTap});

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return RuneCard(
      color: tokens.stoneRaised,
      borderColor: tokens.rune,
      margin: margin,
      padding: padding,
      onTap: onTap,
      child: child,
    );
  }
}

/// Section title in the title font, left-aligned like any Material section,
/// with an optional trailing action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 8),
    this.trailing,
  });

  final String title;
  final EdgeInsetsGeometry padding;

  /// Optional widget at the end of the row (e.g. an action button).
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium,
              semanticsLabel: title,
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

/// Thin rule between groups, in the set's line colour.
class RuneDivider extends StatelessWidget {
  const RuneDivider({super.key, this.padding = const EdgeInsets.symmetric(vertical: 8)});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Container(height: 1, color: context.tokens.rune.withValues(alpha: 0.8)),
  );
}
