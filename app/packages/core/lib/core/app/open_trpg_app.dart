import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../motion/motion_settings.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';
import '../update/update_gate.dart';
import '../../features/desktop/data/desktop_workspace.dart';
import '../../features/desktop/ui/desktop_shell.dart';
import '../../features/dice/three_d/dice_throw.dart';
import '../../features/settings/data/appearance_controller.dart';

/// The app every host runs (the Android app `opentrpg` and the desktop
/// `opentrpg_desktop`): the router, the theme of the chosen set and fonts, the
/// text size and the motion of "Personalización", and the update gate. On a
/// computer, once signed in, the router gives way to the sidebar and tabs of
/// [DesktopShell] (one router per tab).
class OpenTrpgApp extends ConsumerWidget {
  const OpenTrpgApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final appearance = ref.watch(appearanceProvider);
    final reducedMotion = ref.watch(motionSettingsProvider) == MotionPreference.reduced;
    return MaterialApp.router(
      title: AppConfig.appName,
      theme: AppTheme.light(
        palette: appearance.palette,
        fonts: appearance.fonts,
        style: appearance.style,
      ),
      darkTheme: AppTheme.dark(
        palette: appearance.palette,
        fonts: appearance.fonts,
        style: appearance.style,
      ),
      themeMode: appearance.themeMode,
      locale: const Locale('es'),
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final scale = appearance.textSize.scale;
        return MediaQuery(
          data: scale == 1
              ? media
              : media.copyWith(textScaler: TextScaler.linear(media.textScaler.scale(1) * scale)),
          child: MotionScope(
            reduced: reducedMotion,
            // Rolls are thrown over everything, sheets and dialogs included.
            child: DiceThrowLayer(
              child: UpdateGate(
                navigatorKey: router.routerDelegate.navigatorKey,
                frontNavigator: () => ref.read(desktopNavigatorSlotProvider).key,
                child: DesktopGate(child: child ?? const SizedBox.shrink()),
              ),
            ),
          ),
        );
      },
    );
  }
}
