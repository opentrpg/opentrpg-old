import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../data/characters_controller.dart';
import '../domain/character_permissions.dart';
import 'change_owner_dialog.dart';

Future<void> deleteCharacter(BuildContext context, WidgetRef ref, CharacterDetail character) async {
  final l10n = context.l10n;
  final confirmed = await confirmAction(
    context,
    title: l10n.characterPageDeleteTitle,
    message: l10n.characterPageDeleteMessage(character.name),
    confirmLabel: l10n.characterPageDeleteConfirm,
  );
  if (!confirmed || !context.mounted) return;
  final router = GoRouter.of(context);
  final done = await runAction(
    context,
    () => ref.read(characterControllerProvider(character.id).notifier).delete(),
    success: l10n.characterPageDeleted,
    describe: describeCharacterError,
  );
  if (!done) return;
  if (router.canPop()) {
    router.pop();
  } else {
    router.go(AppRoutes.campaignSection(character.campaignId, CampaignSection.characters));
  }
}

Future<void> changeCharacterOwner(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
) async {
  final l10n = context.l10n;
  final members =
      ref.read(campaignDetailControllerProvider(character.campaignId)).value?.members ?? const [];
  final picked = await pickCharacterOwner(
    context,
    characterName: character.name,
    members: members,
    currentOwnerUserId: character.ownerUserId,
  );
  if (picked == null || !context.mounted) return;
  final name = members.where((m) => m.userId == picked.userId).firstOrNull?.displayName;
  await runAction(
    context,
    () => ref.read(characterControllerProvider(character.id).notifier).setOwner(picked.userId),
    success: name == null
        ? l10n.characterPageOwnerNpc(character.name)
        : l10n.characterPageOwnerChanged(character.name, name),
    describe: describeCharacterError,
  );
}

Widget buildCharacterTitle(BuildContext context, GameSystemUi system, CharacterDetail character) {
  final headline = system.characterHeadline(character, compact: true);
  return system.characterAccent(
    character,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          character.name,
          key: const Key('character-title'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        if (headline != null)
          DefaultTextStyle.merge(
            key: const Key('character-headline'),
            style: Theme.of(context).textTheme.bodySmall,
            child: headline,
          ),
      ],
    ),
  );
}

List<Widget> buildCharacterMenu(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
  CharacterPermissions permissions,
) => [
  if (permissions.canDelete || permissions.isDm)
    PopupMenuButton<String>(
      key: const Key('character-menu'),
      onSelected: (value) => value == 'owner'
          ? changeCharacterOwner(context, ref, character)
          : deleteCharacter(context, ref, character),
      itemBuilder: (_) => [
        if (permissions.isDm)
          PopupMenuItem(
            key: const Key('character-menu-owner'),
            value: 'owner',
            child: Text(context.l10n.characterPageMenuOwner),
          ),
        if (permissions.canDelete)
          PopupMenuItem(value: 'delete', child: Text(context.l10n.characterPageMenuDelete)),
      ],
    ),
];
