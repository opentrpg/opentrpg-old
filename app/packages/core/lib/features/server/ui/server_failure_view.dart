import 'package:flutter/material.dart';

import '../../../core/server/server_probe.dart';
import '../../../core/theme/components.dart';
import '../../../core/ui/arrow_text.dart';
import '../../../l10n/core_localizations.dart';

class ServerFailureView extends StatelessWidget {
  const ServerFailureView({
    super.key,
    required this.failure,
    required this.probing,
    required this.onTrust,
  });

  final ServerProbeException failure;
  final bool probing;
  final void Function(String fingerprint) onTrust;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = CoreLocalizations.of(context);
    final fingerprint = failure.fingerprint;
    final isCertificate = failure.failure == ServerProbeFailure.certificate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          failure.message(l10n),
          key: const Key('server-error'),
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
        ),
        if (isCertificate) ...[
          const SizedBox(height: 8),
          ArrowText(
            l10n.serverPageCaHint,
            key: const Key('server-ca-hint'),
            style: theme.textTheme.bodySmall,
          ),
        ],
        if (isCertificate && fingerprint != null) ...[
          const SizedBox(height: 12),
          Text(l10n.serverPageFingerprintLabel, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          SelectableText(
            fingerprint,
            key: const Key('server-fingerprint'),
            style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
          ),
          const SizedBox(height: 4),
          Text(l10n.serverPageTrustWarning, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          FilledButton.tonal(
            key: const Key('server-trust'),
            style: tonalButtonStyle(context),
            onPressed: probing ? null : () => onTrust(fingerprint),
            child: Text(l10n.serverPageTrust),
          ),
        ],
      ],
    );
  }
}
