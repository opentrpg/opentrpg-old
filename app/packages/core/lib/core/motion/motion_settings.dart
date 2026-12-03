import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/local_preferences.dart';

enum MotionPreference { all, reduced }

const motionPreferenceKey = 'appearance.motion';

class MotionSettingsController extends Notifier<MotionPreference> {
  @override
  MotionPreference build() {
    final stored = ref.read(localPreferencesProvider)?.getString(motionPreferenceKey);
    return stored == MotionPreference.reduced.name
        ? MotionPreference.reduced
        : MotionPreference.all;
  }

  void select(MotionPreference preference) {
    state = preference;
    ref.read(localPreferencesProvider)?.setString(motionPreferenceKey, preference.name).ignore();
  }

  void reset() {
    state = MotionPreference.all;
    ref.read(localPreferencesProvider)?.remove(motionPreferenceKey).ignore();
  }
}

final motionSettingsProvider = NotifierProvider<MotionSettingsController, MotionPreference>(
  MotionSettingsController.new,
);

class MotionScope extends InheritedWidget {
  const MotionScope({super.key, required this.reduced, required super.child});

  final bool reduced;

  static bool reducedOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<MotionScope>();
    return (scope?.reduced ?? false) || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  @override
  bool updateShouldNotify(MotionScope oldWidget) => reduced != oldWidget.reduced;
}
