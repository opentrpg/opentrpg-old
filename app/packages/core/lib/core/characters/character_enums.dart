import 'package:flutter/foundation.dart' show immutable;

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

@immutable
class ChangeRequestType {
  const ChangeRequestType(this.apiValue);

  static const activate = ChangeRequestType('Activate');
  static const editSheet = ChangeRequestType('EditSheet');
  static const addItem = ChangeRequestType('AddItem');
  static const removeItem = ChangeRequestType('RemoveItem');
  static const customItem = ChangeRequestType('CustomItem');
  static const adjustMoney = ChangeRequestType('AdjustMoney');
  static const other = ChangeRequestType('Other');

  static const coreTypes = [
    activate,
    editSheet,
    addItem,
    removeItem,
    customItem,
    adjustMoney,
    other,
  ];

  final String apiValue;

  bool get isCore => coreTypes.contains(this);

  String? get coreLabel {
    final s = characterStrings();
    return switch (this) {
      activate => s.changeRequestTypeActivate,
      editSheet => s.changeRequestTypeEditSheet,
      addItem => s.changeRequestTypeAddItem,
      removeItem => s.changeRequestTypeRemoveItem,
      customItem => s.changeRequestTypeCustomItem,
      adjustMoney => s.changeRequestTypeAdjustMoney,
      other => s.changeRequestTypeOther,
      _ => null,
    };
  }

  static ChangeRequestType fromApi(Object? value) {
    final text = jsonStr(value);
    if (text.isEmpty) return other;
    for (final type in coreTypes) {
      if (type.apiValue.toLowerCase() == text.toLowerCase()) return type;
    }
    return ChangeRequestType(text);
  }

  @override
  bool operator ==(Object other) => other is ChangeRequestType && other.apiValue == apiValue;

  @override
  int get hashCode => apiValue.hashCode;

  @override
  String toString() => 'ChangeRequestType($apiValue)';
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
