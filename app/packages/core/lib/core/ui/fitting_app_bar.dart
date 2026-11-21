import 'package:flutter/material.dart';

/// Vertical padding around a two-line title.
const double _padding = 8;

/// Spacing the toolbar leaves on each side of a centred title.
const double _titleSpacing = NavigationToolbar.kMiddleSpacing;

/// An [AppBar] whose title goes to two lines before it is cut, like the bar
/// of a campaign: when [title] does not fit in one line of the bar's style, it
/// is set in `titleMedium` (Cinzel 16, leading 1.2) on up to two lines and the
/// bar grows with it. Long names ("Subir de nivel · Brenna Alzafuego", a shop
/// called "La Forja de Brumahonda") stay whole at 400 dp, also at 1.3x.
///
/// [leading] says whether the bar shows a leading widget (the back arrow) and
/// [actionCount] how many 48 dp actions it has, to know the width left to the
/// title.
AppBar fittingTitleAppBar(
  BuildContext context, {
  required String title,
  Key? titleKey,
  bool leading = true,
  bool automaticallyImplyLeading = true,
  int actionCount = 0,
  List<Widget>? actions,
}) {
  final theme = Theme.of(context);
  final oneLineStyle =
      theme.appBarTheme.titleTextStyle ?? theme.textTheme.titleLarge ?? const TextStyle();
  final twoLineStyle = (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
    color: oneLineStyle.color,
    height: 1.2,
  );
  final width =
      MediaQuery.sizeOf(context).width -
      (leading ? kToolbarHeight : 0) -
      actionCount * kMinInteractiveDimension -
      2 * _titleSpacing;
  final scaler = MediaQuery.textScalerOf(context);
  final direction = Directionality.of(context);

  TextPainter paint(TextStyle style, int lines) => TextPainter(
    text: TextSpan(text: title, style: style),
    textDirection: direction,
    textScaler: scaler,
    maxLines: lines,
  )..layout(maxWidth: width < 1 ? 1 : width);

  final single = paint(oneLineStyle, 1);
  final fits = !single.didExceedMaxLines;
  single.dispose();
  if (fits) {
    return AppBar(
      automaticallyImplyLeading: automaticallyImplyLeading,
      title: Text(title, key: titleKey),
      actions: actions,
    );
  }
  final pair = paint(twoLineStyle, 2);
  final height = pair.height + 2 * _padding;
  pair.dispose();
  return AppBar(
    automaticallyImplyLeading: automaticallyImplyLeading,
    toolbarHeight: height < kToolbarHeight ? kToolbarHeight : height.ceilToDouble(),
    title: Text(
      title,
      key: titleKey,
      style: twoLineStyle,
      softWrap: true,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      textAlign: TextAlign.center,
    ),
    actions: actions,
  );
}
