import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auto_update_check.dart';
import 'update_controller.dart';
import 'update_ui.dart';

class UpdateGate extends ConsumerStatefulWidget {
  const UpdateGate({
    super.key,
    required this.navigatorKey,
    this.frontNavigator,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;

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
    await showUpdateDialog(
      navigatorContext,
      release,
      autoInstall: ref.read(autoUpdateInstallProvider),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
