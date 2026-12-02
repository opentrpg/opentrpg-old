import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/file_transfer.dart';
import '../../../core/ui/app_message.dart';
import 'dice_pack.dart';

/// The "Aplicación" rows about the dice: 3D on or off, and the pack of dice
/// loaded from a file (with who made it), or the built-in ones.
class DiceSettingsTiles extends ConsumerWidget {
  const DiceSettingsTiles({super.key});

  Future<void> _load(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await ref.read(localFilePickerProvider)(extensions: ['json']);
    if (picked == null) return;
    try {
      final pack = await ref.read(dicePackProvider.notifier).install(picked.path);
      showAppMessageWith(messenger, 'Dados "${pack.name}" cargados.');
    } on FormatException catch (error) {
      showAppMessageWith(messenger, error.message);
    } catch (_) {
      showAppMessageWith(messenger, 'No se pudo leer el paquete de dados.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final threeD = ref.watch(diceThreeDProvider);
    final pack = ref.watch(dicePackProvider).value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwitchListTile(
          key: const Key('home-dice-3d'),
          secondary: const Icon(Icons.casino_outlined),
          title: const Text('Dados en 3D'),
          subtitle: const Text('Al tirar, los dados caen y muestran el resultado'),
          value: threeD,
          onChanged: (value) => ref.read(diceThreeDProvider.notifier).set(value),
        ),
        if (threeD)
          ListTile(
            key: const Key('home-dice-pack'),
            leading: const Icon(Icons.style_outlined),
            title: Text(pack == null ? 'Cargar paquete de dados' : 'Dados: ${pack.name}'),
            subtitle: Text(
              pack == null
                  ? 'Un archivo .json con modelos y textura'
                  : [if (pack.credit.isNotEmpty) pack.credit, 'Tocá para cambiarlo'].join('\n'),
            ),
            isThreeLine: pack != null && pack.credit.isNotEmpty,
            onTap: () => _load(context, ref),
            trailing: pack == null
                ? null
                : IconButton(
                    key: const Key('home-dice-pack-remove'),
                    tooltip: 'Volver a los dados de la app',
                    icon: const Icon(Icons.close),
                    onPressed: () => ref.read(dicePackProvider.notifier).remove(),
                  ),
          ),
      ],
    );
  }
}
