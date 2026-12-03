import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/session_end.dart';
import 'session_ended_sheet.dart';

class SessionEndedGate extends ConsumerStatefulWidget {
  const SessionEndedGate({
    super.key,
    required this.navigatorKey,
    this.frontNavigator,
    this.location,
    required this.child,
  });

  final GlobalKey<NavigatorState> navigatorKey;

  final GlobalKey<NavigatorState>? Function()? frontNavigator;

  final String? Function()? location;

  final Widget child;

  @override
  ConsumerState<SessionEndedGate> createState() => _SessionEndedGateState();
}

class _SessionEndedGateState extends ConsumerState<SessionEndedGate> {
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual<int?>(sessionEndProvider.select((end) => end?.prompts), (previous, prompts) {
      if (prompts != null && prompts != previous) {
        WidgetsBinding.instance
          ..addPostFrameCallback((_) => _show())
          ..ensureVisualUpdate();
      }
    }, fireImmediately: true);
  }

  Future<void> _show() async {
    if (!mounted || _showing || ref.read(sessionEndProvider) == null) return;
    final navigatorContext =
        widget.navigatorKey.currentContext ?? widget.frontNavigator?.call()?.currentContext;
    if (navigatorContext == null || !navigatorContext.mounted) return;
    _showing = true;
    final choice = await showSessionEndedSheet(navigatorContext);
    _showing = false;
    if (!mounted || choice != SessionEndedChoice.signIn) return;
    await ref.read(authControllerProvider.notifier).signInAgain(location: widget.location?.call());
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
