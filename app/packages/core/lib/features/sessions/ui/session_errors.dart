import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/network/api_error.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';

Map<int, String> get sessionErrorMessages {
  final strings = lookupCoreLocalizations(deviceLocale());
  return {
    400: strings.sessionsErrorBadRequest,
    403: strings.sessionsErrorForbidden,
    404: strings.sessionsErrorNotFound,
    409: strings.sessionsErrorConflict,
  };
}

String describeSessionError(Object error, {Map<int, String> byStatus = const {}}) {
  if (error is DioException && error.response?.statusCode == 400 && !byStatus.containsKey(400)) {
    final detail = problemDetail(error);
    if (detail != null) return detail;
  }
  return describeApiError(error, byStatus: {...sessionErrorMessages, ...byStatus});
}

class SessionErrorView extends StatelessWidget {
  const SessionErrorView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(describeSessionError(error), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.l10n.sessionsRetry),
            ),
          ],
        ),
      ),
    );
  }
}
