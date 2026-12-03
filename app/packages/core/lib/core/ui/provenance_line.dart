import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../catalog/catalog_provenance.dart';

class ProvenanceLine extends StatelessWidget {
  const ProvenanceLine(this.provenance, {super.key});

  final CatalogProvenance? provenance;

  @override
  Widget build(BuildContext context) {
    final provenance = this.provenance;
    if (provenance == null || provenance.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 2, bottom: 4),
      child: Text(
        provenance.label(context.l10n.catalogProvenancePage),
        key: const Key('catalog-provenance'),
        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}
