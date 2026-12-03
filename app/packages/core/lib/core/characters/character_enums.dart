import 'character_strings.dart';
import 'json_parsing.dart';

enum CharacterStatus {
  draft('Draft'),
  active('Active');

  const CharacterStatus(this.apiValue);

  final String apiValue;

  String get label {
    final s = characterStrings();
    return switch (this) {
      CharacterStatus.draft => s.characterStatusDraft,
      CharacterStatus.active => s.characterStatusActive,
    };
  }

  static CharacterStatus fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, CharacterStatus.draft);
}

enum ChangeRequestType {
  activate('Activate'),
  editSheet('EditSheet'),
  addItem('AddItem'),
  removeItem('RemoveItem'),
  customItem('CustomItem'),
  adjustMoney('AdjustMoney'),
  other('Other'),
  companion('Companion'),
  itemEnhancement('ItemEnhancement'),
  retrainChoice('RetrainChoice');

  const ChangeRequestType(this.apiValue);

  final String apiValue;

  String get label {
    final s = characterStrings();
    return switch (this) {
      ChangeRequestType.activate => s.changeRequestTypeActivate,
      ChangeRequestType.editSheet => s.changeRequestTypeEditSheet,
      ChangeRequestType.addItem => s.changeRequestTypeAddItem,
      ChangeRequestType.removeItem => s.changeRequestTypeRemoveItem,
      ChangeRequestType.customItem => s.changeRequestTypeCustomItem,
      ChangeRequestType.adjustMoney => s.changeRequestTypeAdjustMoney,
      ChangeRequestType.other => s.changeRequestTypeOther,
      ChangeRequestType.companion => s.changeRequestTypeCompanion,
      ChangeRequestType.itemEnhancement => s.changeRequestTypeItemEnhancement,
      ChangeRequestType.retrainChoice => s.changeRequestTypeRetrainChoice,
    };
  }

  static ChangeRequestType fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, ChangeRequestType.other);
}

enum ChangeRequestStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const ChangeRequestStatus(this.apiValue);

  final String apiValue;

  String get label {
    final s = characterStrings();
    return switch (this) {
      ChangeRequestStatus.pending => s.changeRequestStatusPending,
      ChangeRequestStatus.approved => s.changeRequestStatusApproved,
      ChangeRequestStatus.rejected => s.changeRequestStatusRejected,
      ChangeRequestStatus.cancelled => s.changeRequestStatusCancelled,
    };
  }

  static ChangeRequestStatus fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, ChangeRequestStatus.pending);
}
