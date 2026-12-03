import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_error.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/models.dart';

Future<bool> runWrite(
  BuildContext context,
  Future<InventoryWriteResult> Function() action, {
  required String applied,
  required String gm,
  Map<int, String> errors = const {},
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final sentToDm = context.l10n.itemsSentToDm(gm);
  InventoryWriteResult? result;
  final done = await runAction(
    context,
    () async => result = await action(),
    errors: errors,
    describe: describeItemError,
  );
  if (!done) return false;
  showAppMessageWith(messenger, result is InventoryPending ? sentToDm : applied);
  return true;
}

Future<bool> runItemAction(
  BuildContext context,
  Future<void> Function() action, {
  String? success,
  Map<int, String> errors = const {},
}) => runAction(context, action, success: success, errors: errors, describe: describeItemError);

class ItemsErrorView extends StatelessWidget {
  const ItemsErrorView({super.key, required this.error, required this.onRetry, this.byStatus});

  final Object error;
  final VoidCallback onRetry;
  final Map<int, String>? byStatus;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              describeItemError(error, byStatus: byStatus ?? const {}),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.itemsRetry),
            ),
          ],
        ),
      ),
    );
  }
}
