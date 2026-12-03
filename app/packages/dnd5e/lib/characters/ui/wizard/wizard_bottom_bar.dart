import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../../l10n/dnd5e_l10n.dart';

class WizardBottomBar extends StatelessWidget {
  const WizardBottomBar({
    super.key,
    required this.error,
    required this.submitError,
    required this.isFirst,
    required this.isLast,
    required this.submitting,
    required this.advancing,
    required this.onBack,
    required this.onNext,
    required this.onSubmit,
  });

  final String? error;
  final String? submitError;
  final bool isFirst;
  final bool isLast;
  final bool submitting;
  final bool advancing;
  final VoidCallback onBack;
  final VoidCallback onNext;
  final VoidCallback onSubmit;

  Widget _message(BuildContext context, String text, Key key) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        key: key,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (error != null) _message(context, error!, const Key('wizard-error')),
        if (submitError != null) _message(context, submitError!, const Key('wizard-submit-error')),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                OutlinedButton.icon(
                  key: const Key('wizard-back'),
                  onPressed: isFirst || submitting ? null : onBack,
                  icon: const Icon(Icons.arrow_back),
                  label: Text(l.wizardBack),
                ),
                const Spacer(),
                if (isLast)
                  OfflineAware(
                    builder: (context, canWrite) => FilledButton.icon(
                      key: const Key('wizard-submit'),
                      onPressed: canWrite && !submitting ? onSubmit : null,
                      icon: submitting
                          ? const SizedBox.square(
                              dimension: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: Text(l.wizardCreate),
                    ),
                  )
                else
                  FilledButton.icon(
                    key: const Key('wizard-next'),
                    onPressed: advancing ? null : onNext,
                    icon: const Icon(Icons.arrow_forward),
                    label: Text(l.wizardNext),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
