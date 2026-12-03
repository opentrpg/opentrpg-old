import 'package:material_ui/material_ui.dart';

import '../../../../l10n/core_l10n.dart';

enum PlayerSubview {
  combat(Icons.shield_outlined),
  detail(Icons.menu_book_outlined);

  const PlayerSubview(this.icon);

  String label(CoreLocalizations strings) => switch (this) {
    PlayerSubview.combat => strings.sessionPlayerCombat,
    PlayerSubview.detail => strings.sessionPlayerDetail,
  };

  final IconData icon;
}
