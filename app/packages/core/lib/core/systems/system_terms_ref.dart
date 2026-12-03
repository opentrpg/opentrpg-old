import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'game_system_ui.dart';
import 'system_registry.dart';

export 'system_terms.dart';

extension SystemTermsRef on WidgetRef {
  GameSystemUi watchSystem([String? campaignId]) => campaignId == null
      ? watch(defaultGameSystemUiProvider)
      : watch(campaignSystemUiProvider(campaignId));

  GameSystemUi readSystem([String? campaignId]) => campaignId == null
      ? read(defaultGameSystemUiProvider)
      : read(campaignSystemUiProvider(campaignId));

  String watchGm(BuildContext context, [String? campaignId]) =>
      watchSystem(campaignId).gameMasterTerm(context).short;

  String readGm(BuildContext context, [String? campaignId]) =>
      readSystem(campaignId).gameMasterTerm(context).short;
}
