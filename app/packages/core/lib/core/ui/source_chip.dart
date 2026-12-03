import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/core_l10n.dart';
import '../../l10n/device_locale.dart';
import '../catalog/catalog_models.dart';
import '../catalog/catalog_sources.dart';

const baseSourceId = 'srd';

String? sourceLabel(
  String? source,
  Map<String, String> names, [
  CoreLocalizations? l10n,
  bool showBase = false,
]) {
  if (source == null || source.isEmpty) return null;
  if (source == baseSourceId) return showBase ? names[source] ?? source.toUpperCase() : null;
  if (source == 'homebrew') {
    return (l10n ?? lookupCoreLocalizations(deviceLocale())).sourceChipHomebrew;
  }
  return names[source] ?? source;
}

class SourceChip extends ConsumerWidget {
  const SourceChip(this.source, {super.key, this.showBase = false});

  final String? source;
  final bool showBase;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final source = this.source;
    if (source == null || source.isEmpty || (source == baseSourceId && !showBase)) {
      return const SizedBox.shrink();
    }
    final String? label;
    if (source == 'homebrew') {
      label = context.l10n.sourceChipHomebrew;
    } else {
      final sources = ref.watch(catalogSourcesProvider);
      if (sources.isLoading) return const SizedBox.shrink();
      final names = {for (final s in sources.value ?? const <CatalogSource>[]) s.id: s.name};
      label = sourceLabel(source, names, context.l10n, showBase);
    }
    if (label == null) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: Key('source-chip-$source'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onTertiaryContainer),
      ),
    );
  }
}

class NameWithSource extends StatelessWidget {
  const NameWithSource(this.name, this.source, {super.key, this.style, this.showBase = false});

  final String name;
  final String? source;
  final TextStyle? style;
  final bool showBase;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(name, style: style),
        SourceChip(source, showBase: showBase),
      ],
    );
  }
}
