import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/campaigns/data/campaigns_controller.dart';
import '../../l10n/core_localizations.dart';
import '../../l10n/device_locale.dart';

final alertTitleProvider = Provider<String Function(String? campaignId)>(
  (ref) =>
      (campaignId) =>
          (campaignId == null
              ? null
              : ref.read(campaignDetailControllerProvider(campaignId)).value?.name) ??
          lookupCoreLocalizations(deviceLocale()).campaignShellDefaultName,
);
