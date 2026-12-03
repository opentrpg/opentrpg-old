import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/network/trust_store.dart';
import '../../../core/router/app_router.dart';
import '../../../core/server/server_config_controller.dart';
import '../../../core/server/server_probe.dart';
import '../../../core/server/server_url.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import 'server_diagnostics_view.dart';
import 'server_failure_view.dart';
import 'server_live_connection.dart';
import 'server_recent_list.dart';

class ServerPage extends ConsumerStatefulWidget {
  const ServerPage({super.key});

  @override
  ConsumerState<ServerPage> createState() => _ServerPageState();
}

class _ServerPageState extends ConsumerState<ServerPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _urlController;

  bool _probing = false;
  bool _saving = false;
  ServerProbeResult? _result;
  ServerProbeException? _failure;

  @override
  void initState() {
    super.initState();
    _urlController = TextEditingController(text: ref.read(serverConfigProvider).baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _clearResult() {
    _result = null;
    _failure = null;
  }

  void _select(String url) {
    setState(() {
      _urlController.text = url;
      _clearResult();
    });
  }

  Future<void> _probe() async {
    if (!_formKey.currentState!.validate()) return;
    final url = normalizeServerUrl(_urlController.text);
    final host = serverHost(url);
    final pinned = host == null ? null : ref.read(serverConfigProvider).trustedFingerprints[host];
    setState(() {
      _probing = true;
      _clearResult();
    });
    try {
      final result = await ref.read(serverProbeProvider).check(url, pinnedFingerprint: pinned);
      if (!mounted) return;
      setState(() => _result = result);
    } on ServerProbeException catch (e) {
      if (!mounted) return;
      setState(() => _failure = e);
    } catch (_) {
      if (!mounted) return;
      setState(() => _failure = const ServerProbeException(ServerProbeFailure.unreachable));
    } finally {
      if (mounted) setState(() => _probing = false);
    }
  }

  Future<void> _trustAndRetry(String fingerprint) async {
    final host = serverHost(normalizeServerUrl(_urlController.text));
    if (host == null) return;
    await ref.read(serverConfigProvider.notifier).trustFingerprint(host, fingerprint);
    if (!mounted) return;
    await _probe();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(serverConfigProvider.notifier).setBaseUrl(_urlController.text);
      if (!mounted) return;
      final auth = ref.read(authControllerProvider);
      context.go(auth is AuthSignedIn ? AppRoutes.home : AppRoutes.login);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final config = ref.watch(serverConfigProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.serverPageTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Form(
                  key: _formKey,
                  child: TextFormField(
                    key: const Key('server-url'),
                    controller: _urlController,
                    keyboardType: TextInputType.url,
                    textInputAction: TextInputAction.done,
                    autocorrect: false,
                    onChanged: (_) => setState(_clearResult),
                    onFieldSubmitted: (_) => _probing ? null : _probe(),
                    decoration: InputDecoration(
                      labelText: l10n.serverPageUrlLabel,
                      hintText: 'http://192.168.1.50:8080',
                      helperText: l10n.serverPageUrlHelper,
                      border: const OutlineInputBorder(),
                    ),
                    validator: (value) => validateServerUrl(value)?.message(l10n),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.serverPageUserCerts(ref.watch(trustedUserCertificateCountProvider)),
                  key: const Key('server-user-certs'),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  key: const Key('server-test'),
                  onPressed: _probing || _saving ? null : _probe,
                  icon: spinnerOr(_probing, Icons.wifi_tethering),
                  label: Text(l10n.serverPageTest),
                ),
                const SizedBox(height: 8),
                ServerDiagnosticsSection(blocked: _probing || _saving),
                if (_result != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    l10n.serverPageConnected(_result!.name, _result!.version),
                    key: const Key('server-result'),
                    style: theme.textTheme.bodyMedium?.copyWith(color: context.tokens.mossText),
                  ),
                ],
                if (_failure != null)
                  ServerFailureView(failure: _failure!, probing: _probing, onTrust: _trustAndRetry),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('server-save'),
                  onPressed: _probing || _saving ? null : _save,
                  child: Text(l10n.serverPageSave),
                ),
                if (config.recentUrls.isNotEmpty)
                  ServerRecentList(
                    urls: config.recentUrls,
                    current: config.baseUrl,
                    onSelect: _select,
                    onRemove: ref.read(serverConfigProvider.notifier).removeRecent,
                  ),
                const ServerLiveConnection(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
