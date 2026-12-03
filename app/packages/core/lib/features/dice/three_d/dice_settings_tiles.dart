import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_transfer.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import 'dice_pack.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/app_icon.dart';

class DiceSettingsTiles extends ConsumerWidget {
  const DiceSettingsTiles({super.key});

  Future<void> _load(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = context.l10n;
    final picked = await ref.read(localFilePickerProvider)(extensions: ['json']);
    if (picked == null) return;
    try {
      final pack = await ref.read(dicePackProvider.notifier).install(picked.path);
      showAppMessageWith(messenger, l.diceSettingsPackLoaded(pack.name));
    } on FormatException catch (error) {
      showAppMessageWith(messenger, error.message);
    } catch (_) {
      showAppMessageWith(messenger, l.diceSettingsPackReadFailed);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final threeD = ref.watch(diceThreeDProvider);
    final pack = ref.watch(dicePackProvider).value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwitchListTile(
          key: const Key('home-dice-3d'),
          secondary: const AppIcon(AppIcons.dice),
          title: Text(l.diceSettings3dTitle),
          subtitle: Text(l.diceSettings3dSubtitle),
          value: threeD,
          onChanged: (value) => ref.read(diceThreeDProvider.notifier).set(value),
        ),
        if (threeD)
          ListTile(
            key: const Key('home-dice-pack'),
            leading: const Icon(Icons.style_outlined),
            title: Text(
              pack == null ? l.diceSettingsPackLoad : l.diceSettingsPackActive(pack.name),
            ),
            subtitle: Text(
              pack == null
                  ? l.diceSettingsPackHint
                  : [if (pack.credit.isNotEmpty) pack.credit, l.diceSettingsPackChange].join('\n'),
            ),
            isThreeLine: pack != null && pack.credit.isNotEmpty,
            onTap: () => _load(context, ref),
            trailing: pack == null
                ? null
                : IconButton(
                    key: const Key('home-dice-pack-remove'),
                    tooltip: l.diceSettingsPackRemove,
                    icon: const Icon(Icons.close),
                    onPressed: () => ref.read(dicePackProvider.notifier).remove(),
                  ),
          ),
      ],
    );
  }
}
