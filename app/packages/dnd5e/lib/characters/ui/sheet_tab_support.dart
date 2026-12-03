import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart' show sheetListBottomPadding;

const raceSpellClassIndex = 'race';

String titleFromSpellIndex(String index) {
  final text = index.replaceAll('-', ' ');
  return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
}

TextStyle? sheetNumeric(TextStyle? style) =>
    style == null ? AppTypography.numeric : style.merge(AppTypography.numeric);

class SheetTabList extends StatelessWidget {
  const SheetTabList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      key: const Key('sheet-tab-list'),
      padding: EdgeInsets.fromLTRB(16, 8, 16, sheetListBottomPadding(context)),
      children: children,
    );
  }
}
