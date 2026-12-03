import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'rest_actions.dart';
import '../../domain/rest_descriptions.dart';

export 'hit_dice_picker.dart';
export 'rest_request_sheet.dart';
export 'short_rest_dialog.dart';

class RestSection extends ConsumerStatefulWidget {
  const RestSection({super.key, required this.character, required this.canEdit, this.isDm = false});

  final CharacterDetail character;
  final bool canEdit;

  final bool isDm;

  @override
  ConsumerState<RestSection> createState() => _RestSectionState();
}

class _RestSectionState extends ConsumerState<RestSection> with RestActions {
  @override
  Widget build(BuildContext context) {
    if (widget.isDm) return _directRests();
    ref.listen(characterControllerProvider(character.id), onCharacterChanged);
    final pending = character.pendingRest;
    return CombatCard(
      title: context.l5e.restTitle,
      child: pending == null ? _requestButtons() : _pendingCard(pending),
    );
  }

  Widget _directRests() {
    final l = context.l5e;
    final canEdit = widget.canEdit;
    return CombatCard(
      title: context.l5e.restTitle,
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              key: const Key('rest-short'),
              onPressed: canEdit ? shortRest : null,
              icon: const AppIcon(AppIcons.campfire, size: 20),
              label: Text(l.restShort),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FilledButton.icon(
              key: const Key('rest-long'),
              onPressed: canEdit ? longRest : null,
              icon: const AppIcon(AppIcons.moon, size: 20),
              label: Text(l.restLong),
            ),
          ),
        ],
      ),
    );
  }

  Widget _requestButtons() {
    final l = context.l5e;
    final canEdit = widget.canEdit;
    return Row(
      children: [
        Expanded(
          child: OfflineAware(
            builder: (context, canWrite) => OutlinedButton.icon(
              key: const Key('rest-request-short'),
              onPressed: canEdit && canWrite ? requestShort : null,
              icon: const AppIcon(AppIcons.campfire, size: 20),
              label: Text(l.restRequestShort, textAlign: TextAlign.center),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OfflineAware(
            builder: (context, canWrite) => FilledButton.icon(
              key: const Key('rest-request-long'),
              onPressed: canEdit && canWrite ? requestLong : null,
              icon: const AppIcon(AppIcons.moon, size: 20),
              label: Text(l.restRequestLong, textAlign: TextAlign.center),
            ),
          ),
        ),
      ],
    );
  }

  Widget _pendingCard(PendingRest pending) {
    final l = context.l5e;
    final canEdit = widget.canEdit;
    return Row(
      key: const Key('rest-pending'),
      children: [
        ReservedGold(
          reason: GoldReason.pending,
          child: AppIcon(
            pending.kind != Dnd5eRest.long ? AppIcons.campfire : AppIcons.moon,
            color: context.tokens.oldGold,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(l.restWaitingForDm(describeDnd5eRest(l, pending)))),
        const SizedBox(width: 8),
        OfflineAware(
          builder: (context, canWrite) => TextButton(
            key: const Key('rest-cancel'),
            onPressed: canEdit && canWrite ? cancelRequest : null,
            child: Text(l.restCancel),
          ),
        ),
      ],
    );
  }
}
