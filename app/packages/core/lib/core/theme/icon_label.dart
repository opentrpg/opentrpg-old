import 'package:material_ui/material_ui.dart';

import 'app_icon.dart';
import 'icons.dart';

class IconLabel extends StatelessWidget {
  const IconLabel(
    this.icon,
    this.text, {
    super.key,
    this.style,
    this.color,
    this.size = 18,
    this.maxLines = 1,
  });

  final AppIcons icon;
  final String text;
  final TextStyle? style;
  final Color? color;
  final double size;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      AppIcon(icon, size: size, color: color),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: style,
          maxLines: maxLines,
          softWrap: maxLines != 1,
          overflow: maxLines == null ? null : TextOverflow.ellipsis,
        ),
      ),
    ],
  );
}

class IconTab extends StatelessWidget {
  const IconTab({super.key, required this.icon, required this.text, this.height});

  final AppIcons icon;
  final String text;
  final double? height;

  @override
  Widget build(BuildContext context) => Tab(height: height, child: IconLabel(icon, text));
}

List<Widget> editPreviewTabs(String prefix, String edit, String preview) => [
  IconTab(key: Key('$prefix-tab-edit'), icon: AppIcons.quill, text: edit),
  IconTab(key: Key('$prefix-tab-preview'), icon: AppIcons.eye, text: preview),
];
