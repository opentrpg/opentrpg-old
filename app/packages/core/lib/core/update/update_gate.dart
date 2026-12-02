import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auto_update_check.dart';
import 'update_controller.dart';
import 'update_ui.dart';

/// When the user turned on [autoUpdateCheckProvider], asks GitHub once the app
/// opens (at most once a day) and offers a newer version in a dialog.
/// [navigatorKey] is the router's navigator, used to show it.
class UpdateGate extends ConsumerStatefulWidget {
  const UpdateGate({
    super.key,
    required this.navigatorKey,
    this.frontNavigator,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;

  /// The navigator in front when the router's is not mounted (the tab in
  /// front of the desktop); null otherwise.
  final GlobalKey<NavigatorState>? Function()? frontNavigator;
  final Widget child;

  @override
  ConsumerState<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends ConsumerState<UpdateGate> {
  @override
  void initState() {
    super.initState();
    ref.listenManual<bool>(autoUpdateCheckProvider, (_, enabled) {
      // After the frame: the check changes providers and may show a dialog.
      if (enabled) WidgetsBinding.instance.addPostFrameCallback((_) => _autoCheck());
    }, fireImmediately: true);
  }

  Future<void> _autoCheck() async {
    if (!mounted) return;
    final outcome = await ref.read(updateControllerProvider.notifier).check();
    if (!mounted || outcome != UpdateCheckOutcome.available) return;
    final release = ref.read(updateControllerProvider);
    final navigatorContext =
        widget.navigatorKey.currentContext ?? widget.frontNavigator?.call()?.currentContext;
    if (release == null || navigatorContext == null || !navigatorContext.mounted) return;
    // With "Instalar solas" the download starts by itself; the dialog shows it
    // and, on the desktop, offers to restart.
    await showUpdateDialog(navigatorContext, release, autoInstall: ref.read(autoUpdateInstallProvider));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
