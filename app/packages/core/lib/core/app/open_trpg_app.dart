import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/app_config.dart';
import '../motion/motion_settings.dart';
import '../router/app_router.dart';
import '../theme/app_theme.dart';
import '../units/measure_units.dart';
import '../update/update_gate.dart';
import '../../features/auth/ui/session_ended_gate.dart';
import '../../features/desktop/data/desktop_workspace.dart';
import '../../features/desktop/ui/desktop_shell.dart';
import '../../features/dice/three_d/dice_throw.dart';
import '../../features/settings/data/appearance_controller.dart';
import '../../l10n/core_l10n.dart';

class OpenTrpgApp extends ConsumerWidget {
  const OpenTrpgApp({super.key, this.localizationsDelegates = const []});

  final List<LocalizationsDelegate<dynamic>> localizationsDelegates;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final appearance = ref.watch(appearanceProvider);
    applyMeasureUnits(appearance.units);
    ref.listen(appearanceProvider.select((a) => a.units), (_, units) {
      applyMeasureUnits(units);
      rebuildForMeasureUnits(context);
    });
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
      supportedLocales: CoreLocalizations.supportedLocales,
      localizationsDelegates: [...coreLocalizationsDelegates, ...localizationsDelegates],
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
            child: DiceThrowLayer(
              child: UpdateGate(
                navigatorKey: router.routerDelegate.navigatorKey,
                frontNavigator: () => ref.read(desktopNavigatorSlotProvider).key,
                child: SessionEndedGate(
                  navigatorKey: router.routerDelegate.navigatorKey,
                  frontNavigator: () => ref.read(desktopNavigatorSlotProvider).key,
                  location: () => router.routerDelegate.currentConfiguration.uri.toString(),
                  child: DesktopGate(child: child ?? const SizedBox.shrink()),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
