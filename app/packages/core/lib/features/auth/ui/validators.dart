import 'package:flutter/widgets.dart';

import '../../../l10n/core_localizations.dart';

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

FormFieldValidator<String> emailValidator(CoreLocalizations l10n) {
  return (value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return l10n.emailValidatorRequired;
    if (!_emailPattern.hasMatch(email)) return l10n.emailValidatorInvalid;
    return null;
  };
}
