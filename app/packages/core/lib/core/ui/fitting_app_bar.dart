import 'package:material_ui/material_ui.dart';

const double _padding = 8;

const double _titleSpacing = NavigationToolbar.kMiddleSpacing;

AppBar fittingTitleAppBar(
  BuildContext context, {
  required String title,
  Key? titleKey,
  bool leading = true,
  Widget? leadingButton,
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
      leading: leadingButton,
      automaticallyImplyLeading: automaticallyImplyLeading,
      title: Text(title, key: titleKey),
      actions: actions,
    );
  }
  final pair = paint(twoLineStyle, 2);
  final height = pair.height + 2 * _padding;
  pair.dispose();
  return AppBar(
    leading: leadingButton,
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
