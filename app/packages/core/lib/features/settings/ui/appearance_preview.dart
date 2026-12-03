import 'package:material_ui/material_ui.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../data/appearance_controller.dart';
import 'appearance_sample_scope.dart';

export 'appearance_sample_scope.dart';

class AppearancePreview extends StatelessWidget {
  const AppearancePreview({
    super.key,
    required this.settings,
    required this.brightness,
    required this.system,
  });

  final AppearanceSettings settings;
  final Brightness brightness;
  final GameSystemUi system;

  @override
  Widget build(BuildContext context) {
    final fonts = settings.fonts;
    final data = AppTheme.build(
      brightness,
      palette: settings.palette,
      fonts: fonts,
      style: settings.style,
      activateFonts: false,
    );
    return Theme(
      data: data,
      child: AppearanceSampleScope(
        numeric: AppTypography.numericOf(fonts),
        name: AppTypography.title(fonts: fonts),
        child: Builder(
          builder: (context) => StyleBackground(
            key: const Key('appearance-preview-area'),
            child: Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 4),
              child: StyledCard(
                key: const Key('appearance-preview'),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                child: system.appearanceSample(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
