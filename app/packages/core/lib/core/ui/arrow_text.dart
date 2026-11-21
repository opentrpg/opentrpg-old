import 'package:flutter/widgets.dart';

import '../theme/app_icon.dart';
import '../theme/icons.dart';

/// The arrow of the texts that say "from → to" ("Fuerza 15 (+2) → 17 (+3)",
/// "Nivel 3 → 4"). The domain keeps it in its strings; [ArrowText] draws it.
const textArrow = '→';

/// [text] with each [textArrow] drawn as the project's arrow icon
/// ([AppIcons.arrowRight]) in a [WidgetSpan], in the colour and at the size
/// of the text: the glyph is missing from the bundled faces, so it would
/// fall back to another font. Without an arrow it is a plain [Text].
class ArrowText extends StatelessWidget {
  const ArrowText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.textAlign,
  });

  /// The text, with its arrows as [textArrow].
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    if (!text.contains(textArrow)) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
        textAlign: textAlign,
      );
    }
    final effective = DefaultTextStyle.of(context).style.merge(style);
    final size = effective.fontSize ?? 14;
    final parts = text.split(textArrow);
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0)
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: AppIcon(
                  AppIcons.arrowRight,
                  size: size,
                  color: effective.color,
                  semanticLabel: 'a',
                ),
              ),
            if (part.isNotEmpty) TextSpan(text: part),
          ],
        ],
      ),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      textAlign: textAlign,
    );
  }
}
