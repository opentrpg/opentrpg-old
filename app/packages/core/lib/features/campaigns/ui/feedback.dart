import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_error.dart';
import '../../../core/ui/app_message.dart';

typedef ErrorDescriber = String Function(Object error, {Map<int, String> byStatus});

Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
  Map<int, String> errors = const {},
  ErrorDescriber describe = describeCampaignError,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  void show(String message) => showAppMessageWith(messenger, message);
  try {
    await action();
    if (success != null) show(success);
    return true;
  } catch (error) {
    show(describe(error, byStatus: errors));
    return false;
  }
}
