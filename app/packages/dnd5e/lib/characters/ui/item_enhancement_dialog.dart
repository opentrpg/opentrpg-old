import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

class ItemEnhancementDialog extends StatefulWidget {
  const ItemEnhancementDialog({
    super.key,
    required this.feature,
    required this.itemName,
    this.kind,
    this.initial = const {},
  });

  final ItemEnhancementFeature feature;
  final String itemName;
  final String? kind;
  final Set<String> initial;

  @override
  State<ItemEnhancementDialog> createState() => _ItemEnhancementDialogState();
}

class _ItemEnhancementDialogState extends State<ItemEnhancementDialog> {
  late final Set<String> _chosen = {...widget.initial};

  bool _enabled(ItemEnhancementOption o) {
    if (_chosen.contains(o.index)) return true;
    if (!o.available) return false;
    if (_chosen.length >= widget.feature.maxPerItem) return false;
    return o.requiresOptions.every(_chosen.contains);
  }

  void _toggle(ItemEnhancementOption o, bool on) => setState(() {
    if (on) {
      _chosen.add(o.index);
    } else {
      _chosen.remove(o.index);
      for (final other in widget.feature.options) {
        if (other.requiresOptions.contains(o.index)) _chosen.remove(other.index);
      }
    }
  });

  String _requires(Dnd5eLocalizations l, ItemEnhancementOption o) {
    final names = o.requiresOptions.map(
      (r) => widget.feature.options.where((x) => x.index == r).firstOrNull?.name ?? r,
    );
    return l.itemEnhancementsRequires(names.join(', '));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final kind = widget.kind;
    final options = [
      for (final o in widget.feature.options)
        if (kind == null || o.effects.appliesToKind(kind)) o,
    ];
    return AlertDialog(
      title: Text(l.itemEnhancementsDialogTitle(widget.itemName)),
      content: SizedBox(
        width: 420,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              l.itemEnhancementsCount(_chosen.length, widget.feature.maxPerItem),
              key: const Key('enhancement-count'),
            ),
            for (final o in options)
              CheckboxListTile(
                key: Key('enhancement-option-${o.index}'),
                value: _chosen.contains(o.index),
                onChanged: _enabled(o) ? (v) => _toggle(o, v ?? false) : null,
                title: Text(o.name),
                subtitle: Text(
                  [
                    if (o.minLevel != null) l.itemEnhancementsLevel(o.minLevel!),
                    if (o.requiresOptions.isNotEmpty) _requires(l, o),
                    ...o.description.take(1),
                  ].join(' · '),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.itemEnhancementsCancel),
        ),
        FilledButton(
          key: const Key('enhancement-save'),
          onPressed: () => Navigator.of(context).pop([
            for (final o in widget.feature.options)
              if (_chosen.contains(o.index)) o.index,
          ]),
          child: Text(l.itemEnhancementsSave),
        ),
      ],
    );
  }
}
