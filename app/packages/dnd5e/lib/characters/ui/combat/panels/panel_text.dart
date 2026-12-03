import 'package:flutter/widgets.dart';

import '../../../../l10n/dnd5e_l10n.dart';

class PanelText extends StatelessWidget {
  const PanelText({super.key, required this.builder});

  final Widget Function(BuildContext context, Dnd5eLocalizations l) builder;

  @override
  Widget build(BuildContext context) => builder(context, context.l5e);
}
