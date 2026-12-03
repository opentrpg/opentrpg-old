import 'package:flutter/widgets.dart';

import '../theme/app_icon.dart';
import '../theme/icons.dart';

const textArrow = '→';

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
