import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../data/alert_permission_prompt.dart';

class AlertPermissionPage extends ConsumerWidget {
  const AlertPermissionPage({super.key});

  void _leave(BuildContext context) {
    if (context.canPop()) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final prompt = ref.read(alertPermissionPromptProvider.notifier);
    var answered = false;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !answered) prompt.notNow();
      },
      child: Scaffold(
        key: const Key('alert-permission-page'),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 2),
                Center(
                  child: Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tokens.stone,
                      border: Border.all(color: tokens.ember, width: 2),
                    ),
                    alignment: Alignment.center,
                    child: AppIcon(AppIcons.bell, size: 56, color: tokens.ember),
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  l.alertPermissionTitle,
                  key: const Key('alert-permission-title'),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(
                  l.alertPermissionBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge,
                ),
                const Spacer(flex: 3),
                FilledButton(
                  key: const Key('alert-permission-turn-on'),
                  onPressed: () async {
                    answered = true;
                    await prompt.turnOn();
                    if (context.mounted) _leave(context);
                  },
                  child: Text(l.alertPermissionTurnOn),
                ),
                const SizedBox(height: 8),
                TextButton(
                  key: const Key('alert-permission-not-now'),
                  onPressed: () {
                    answered = true;
                    prompt.notNow();
                    _leave(context);
                  },
                  child: Text(l.alertPermissionNotNow),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AlertPermissionGate extends ConsumerStatefulWidget {
  const AlertPermissionGate({super.key, required this.route, required this.child});

  final String route;
  final Widget child;

  @override
  ConsumerState<AlertPermissionGate> createState() => _AlertPermissionGateState();
}

class _AlertPermissionGateState extends ConsumerState<AlertPermissionGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offer());
  }

  Future<void> _offer() async {
    if (!await ref.read(alertPermissionPromptProvider.notifier).claim() || !mounted) return;
    await context.push(widget.route);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
