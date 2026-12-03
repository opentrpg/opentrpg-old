import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';

class LevelUpBottomBar extends StatelessWidget {
  const LevelUpBottomBar({
    super.key,
    required this.state,
    required this.step,
    required this.error,
    required this.onBack,
    required this.onNext,
    required this.onConfirm,
  });

  final LevelUpState state;
  final int step;
  final String? error;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final isLast = state.steps[step].kind == LevelUpStepKind.review;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                error!,
                key: const Key('levelup-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                OutlinedButton.icon(
                  key: const Key('levelup-back'),
                  onPressed: step == 0 || state.submitting ? null : onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l.levelUpBack),
                ),
                const Spacer(),
                if (isLast)
                  OfflineAware(
                    builder: (context, canWrite) => FilledButton.icon(
                      key: const Key('levelup-confirm'),
                      onPressed: canWrite && state.canConfirm ? onConfirm : null,
                      icon: state.submitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const AppIcon(AppIcons.levelUp, size: 18),
                      label: Text(l.levelUpConfirm),
                    ),
                  )
                else
                  FilledButton.icon(
                    key: const Key('levelup-next'),
                    onPressed: onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(l.levelUpNext),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
