import 'package:material_ui/material_ui.dart';

import 'contrast.dart';
import 'textures.dart';
import 'tokens.dart';
import 'typography.dart';

const tonalAlphaDark = 0.24;

const tonalAlphaLight = 0.40;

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

const navigationBarMaxTextScale = 1.15;

TextStyle? controlTextStyle(BuildContext context) => Theme.of(context).textTheme.bodyLarge;

TextStyle optionTitleStyle(BuildContext context) {
  final body = Theme.of(context).textTheme.bodyLarge ?? const TextStyle();
  return body.merge(
    AppTypography.sans(weight: FontWeight.w700).copyWith(fontFamily: body.fontFamily),
  );
}

class ParchmentCard extends StatelessWidget {
  const ParchmentCard({super.key, required this.child, this.margin, this.padding, this.onTap});

  final Widget child;

  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) =>
      RuneCard(margin: margin, padding: padding, onTap: onTap, child: child);
}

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

class SectionHeader extends StatelessWidget {
  const SectionHeader(
    this.title, {
    super.key,
    this.padding = const EdgeInsets.fromLTRB(16, 20, 16, 8),
    this.trailing,
  });

  final String title;
  final EdgeInsetsGeometry padding;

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

class RuneDivider extends StatelessWidget {
  const RuneDivider({super.key, this.padding = const EdgeInsets.symmetric(vertical: 8)});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Container(height: 1, color: context.tokens.rune.withValues(alpha: 0.8)),
  );
}
