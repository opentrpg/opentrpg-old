import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/empty_state.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'encounter_frame.dart';

export 'encounter_frame.dart';

class EncounterPage extends StatelessWidget {
  const EncounterPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Scaffold(
      body: SafeArea(
        child: EncounterFrame(
          campaignId: campaignId,
          openPanel: true,
          autofocus: true,
          mapKeys: false,
          leading: const BackButton(),
          center: EmptyState(
            title: l.encounterNoMapsTitle,
            icon: AppIcons.map,
            message: l.encounterNoMapsMessage,
          ),
        ),
      ),
    );
  }
}
