import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_error.dart';
import '../../../l10n/core_localizations.dart';
import '../../../l10n/device_locale.dart';
import '../../campaigns/ui/feedback.dart';

export '../../../core/systems/game_system_ui.dart' show TableCharacter;
export 'character_picker.dart';

String describeTableError(Object error, {Map<int, String> byStatus = const {}}) {
  final status = error is DioException ? error.response?.statusCode : null;
  if ((status == 400 || status == 409) && !byStatus.containsKey(status)) {
    final detail = problemDetail(error);
    if (detail != null) return detail;
  }
  final strings = lookupCoreLocalizations(deviceLocale());
  return describeApiError(
    error,
    byStatus: {403: strings.sessionErrorForbidden, 404: strings.sessionErrorNotFound, ...byStatus},
  );
}

Future<bool> runTableAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
  Map<int, String> errors = const {},
}) => runAction(context, action, success: success, errors: errors, describe: describeTableError);
