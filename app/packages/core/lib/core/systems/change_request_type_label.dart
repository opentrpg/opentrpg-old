import 'package:flutter/widgets.dart';

import '../characters/character_enums.dart';
import 'game_system_capabilities.dart';

extension ChangeRequestTypeLabels on GameSystemCapabilities {
  String requestTypeLabel(BuildContext context, ChangeRequestType type) =>
      type.coreLabel ??
      changeRequestTypeLabel(context, type.apiValue) ??
      ChangeRequestType.other.coreLabel!;
}
