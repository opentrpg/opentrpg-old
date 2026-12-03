import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/router/app_router.dart';

class WizardCloseButton extends StatelessWidget {
  const WizardCloseButton({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context) => CloseButton(
    key: const Key('wizard-close'),
    onPressed: () {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.character(characterId));
      }
    },
  );
}
