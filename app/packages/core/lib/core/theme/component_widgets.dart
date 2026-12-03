import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'contrast.dart';
import 'tokens.dart';
import 'typography.dart';

const tonalAlpha = 0.16;

({Color background, Color foreground, Color border}) tonalButtonColors(
  AppTokens tokens, {
  Color? tone,
}) {
  final color = tone ?? tokens.ember;
  final background = Color.alphaBlend(color.withValues(alpha: tonalAlpha), tokens.stone);
  final foreground = readableOn(color, [background], toward: tokens.bone);
  return (background: background, foreground: foreground, border: color);
}

ButtonStyle tonalButtonStyle(BuildContext context, {Color? tone}) {
  final tokens = context.tokens;
  final colors = tonalButtonColors(tokens, tone: tone);
  final background = colors.background;
  final foreground = colors.foreground;
  return FilledButton.styleFrom(
    backgroundColor: background,
    foregroundColor: foreground,
    iconColor: foreground,
    side: BorderSide(color: colors.border),
    disabledBackgroundColor: tokens.bone.withValues(alpha: 0.12),
    disabledForegroundColor: tokens.bone.withValues(alpha: 0.38),
    disabledIconColor: tokens.bone.withValues(alpha: 0.38),
  );
}

const navigationBarMaxTextScale = 1.15;

TextStyle? controlTextStyle(BuildContext context) => Theme.of(context).textTheme.bodyLarge;

TextStyle optionTitleStyle(BuildContext context) {
  final body = Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
  return body.merge(
    AppTypography.sans(weight: FontWeight.w700).copyWith(fontFamily: body.fontFamily),
  );
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 8),
    this.trailing,
    this.leading,
    this.subtitle,
  });

  const SectionHeader.flush(this.title, {super.key, this.trailing, this.leading, this.subtitle})
    : padding = flushPadding;

  static const flushPadding = EdgeInsets.only(top: 20, bottom: 8);

  final String title;
  final EdgeInsetsGeometry padding;

  final Widget? trailing;

  final Widget? leading;

  final Widget? subtitle;

  static TextStyle styleOf(BuildContext context) {
    final tokens = context.tokens;
    return switch (context.styleTokens.titleCase) {
      SectionTitleCase.smallCaps => AppTypography.sans(
        weight: FontWeight.w700,
        fontSize: 12,
        color: tokens.boneMuted,
      ).copyWith(letterSpacing: 0.6),
      SectionTitleCase.sentence => AppTypography.sans(
        weight: FontWeight.w700,
        fontSize: 16,
        color: tokens.bone,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final smallCaps = context.styleTokens.titleCase == SectionTitleCase.smallCaps;
    final text = Text(
      smallCaps ? title.toUpperCase() : title,
      style: styleOf(context),
      semanticsLabel: title,
    );
    final below = subtitle;
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: below == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(
            child: below == null
                ? text
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [text, const SizedBox(height: 4), below],
                  ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
  }
}

class RuneDivider extends StatelessWidget {
  const RuneDivider({super.key, this.padding = const EdgeInsets.symmetric(vertical: 8)});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Container(height: 1, color: context.tokens.rune.withValues(alpha: 0.8)),
  );
}
