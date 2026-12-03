import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/realtime/connection_diagnostics.dart';
import '../../../core/server/server_config_controller.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/arrow_text.dart';
import '../../../l10n/core_l10n.dart';

class ServerNetworkLines extends StatelessWidget {
  const ServerNetworkLines({super.key, required this.report});

  final NetworkReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final resolution = report.resolutionLine(l10n);
    final hint = report.hint(l10n);
    return Row(
      key: const Key('diagnose-network'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.router_outlined, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(report.networkLine(l10n), style: theme.textTheme.titleSmall),
              if (resolution != null)
                ArrowText(
                  resolution,
                  key: const Key('diagnose-resolution'),
                  style: theme.textTheme.bodySmall,
                ),
              if (hint != null)
                Text(
                  hint,
                  key: const Key('diagnose-network-hint'),
                  style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ServerDiagnosticLine extends StatelessWidget {
  const ServerDiagnosticLine({super.key, required this.result});

  final DiagnosticResult result;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final (icon, color) = switch (result.outcome) {
      DiagnosticOutcome.ok => (Icons.check_circle, context.tokens.mossText),
      DiagnosticOutcome.failed => (Icons.cancel, theme.colorScheme.error),
      DiagnosticOutcome.skipped => (Icons.remove_circle_outline, theme.disabledColor),
    };
    final number = DiagnosticStep.values.indexOf(result.step) + 1;
    final warning = result.ok && result.cause != null;
    return Padding(
      key: Key('diagnose-step-${result.step.name}'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            warning ? Icons.warning_amber_rounded : icon,
            key: Key('diagnose-icon-${result.step.name}-${result.outcome.name}'),
            size: 20,
            color: warning ? context.tokens.arcaneText : color,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$number · ${result.step.title(l10n)}', style: theme.textTheme.titleSmall),
                Text(result.detail, style: theme.textTheme.bodySmall),
                if (result.live case final live?)
                  Text(
                    l10n.diagnosticsLiveTransport(live),
                    key: Key('diagnose-live-${result.step.name}'),
                    style: theme.textTheme.bodySmall,
                  ),
                if (result.cause != null)
                  Text(
                    result.cause!,
                    key: Key('diagnose-cause-${result.step.name}'),
                    style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget spinnerOr(bool busy, IconData icon) => busy
    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
    : Icon(icon);

class ServerDiagnosticsSection extends ConsumerStatefulWidget {
  const ServerDiagnosticsSection({super.key, required this.blocked});

  final bool blocked;

  @override
  ConsumerState<ServerDiagnosticsSection> createState() => _ServerDiagnosticsSectionState();
}

class _ServerDiagnosticsSectionState extends ConsumerState<ServerDiagnosticsSection> {
  bool _diagnosing = false;
  List<DiagnosticResult>? _diagnostics;
  NetworkReport? _network;

  Future<void> _diagnose() async {
    final l10n = context.l10n;
    setState(() {
      _diagnosing = true;
      _diagnostics = const [];
      _network = null;
    });
    try {
      final diagnostics = ref.read(diagnosticsProvider);
      final network = diagnostics.network;
      if (network != null) {
        final report = await network();
        if (mounted) setState(() => _network = report);
      }
      await diagnostics.run(
        l10n,
        onProgress: (results) {
          if (mounted) setState(() => _diagnostics = results);
        },
      );
    } finally {
      if (mounted) setState(() => _diagnosing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final baseUrl = ref.watch(serverConfigProvider).baseUrl;
    final list = _diagnostics;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          key: const Key('server-diagnose'),
          onPressed: _diagnosing || widget.blocked || baseUrl.isEmpty ? null : _diagnose,
          icon: spinnerOr(_diagnosing, Icons.network_check),
          label: Text(l10n.serverPageDiagnose),
        ),
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(l10n.serverPageDiagnoseHint, style: Theme.of(context).textTheme.bodySmall),
        ),
        if (_network != null) ...[
          const SizedBox(height: 12),
          ServerNetworkLines(report: _network!),
        ],
        if (list != null && list.isNotEmpty) ...[
          const SizedBox(height: 12),
          for (final result in list) ServerDiagnosticLine(result: result),
        ],
      ],
    );
  }
}
