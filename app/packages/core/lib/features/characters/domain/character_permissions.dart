import '../../../core/characters/models.dart';
import '../../campaigns/domain/campaign_models.dart';

class CharacterPermissions {
  const CharacterPermissions({
    required this.character,
    required this.myUserId,
    required this.myRole,
  });

  final CharacterDetail character;
  final String myUserId;

  final CampaignRole? myRole;

  bool get isDm => myRole?.isAtLeastDm ?? false;

  bool get isOwner => character.ownerUserId != null && character.ownerUserId == myUserId;

  bool get isDraft => character.status == CharacterStatus.draft;

  bool get canEdit => isDm || isOwner;

  bool get canSubmit => isOwner && !isDm && isDraft && !character.hasPendingActivation;

  bool get canActivate => isDm && isDraft;

  bool get canDelete => isDm || (isOwner && isDraft);
}
