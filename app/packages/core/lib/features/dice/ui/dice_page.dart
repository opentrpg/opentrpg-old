import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import 'dice_sheet.dart';

class DicePage extends StatelessWidget {
  const DicePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.diceTitle)),
      body: const DiceSheet(embedded: true),
    );
  }
}
