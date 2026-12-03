import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart';

final _markup = RegExp(r'[\\*_`\[\]<#|]');
final _block = RegExp(r'^\s*(\||[-*]\s|\d{1,3}\.\s)');

class RichFactRow extends StatelessWidget {
  const RichFactRow(this.label, this.value, {super.key, this.style});

  final String label;
  final String? value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = value?.trim();
    if (text == null || text.isEmpty) return const SizedBox.shrink();
    final bold = label.replaceAllMapped(_markup, (m) => '\\${m.group(0)}');
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: _block.hasMatch(text)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$label:',
                  style: (style ?? Theme.of(context).textTheme.bodyMedium)?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Paragraphs.text(text, style: style),
              ],
            )
          : Paragraphs.text('**$bold:** $text', style: style),
    );
  }
}
