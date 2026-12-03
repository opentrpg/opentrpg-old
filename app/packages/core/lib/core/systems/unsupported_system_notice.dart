import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';

class UnsupportedSystemNotice extends StatelessWidget {
  const UnsupportedSystemNotice({super.key, required this.systemId});

  final String systemId;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Text(
        context.l10n.unsupportedSystemNotice(systemId),
        key: const Key('unsupported-system'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge,
      ),
    ),
  );
}
