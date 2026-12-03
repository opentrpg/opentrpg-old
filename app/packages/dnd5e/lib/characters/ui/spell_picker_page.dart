import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;

import '../../catalog/domain/catalog_format.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../domain/class_theme.dart' show classLabelOf;
import '../models.dart';
import 'spell_picker_loader.dart';
import 'spell_picker_results.dart';

typedef SpellPickerClass = ({String classIndex, String className, int level});

class SpellPickerPage extends ConsumerStatefulWidget {
  const SpellPickerPage({
    super.key,
    required this.classes,
    required this.chosen,
    this.minLevel = 0,
    this.maxLevel,
    this.limit,
    this.title,
    this.campaignId,
  });

  final String? campaignId;
  final List<SpellPickerClass> classes;
  final int minLevel;
  final int? maxLevel;
  final int? limit;
  final String? title;
  final Set<String> chosen;

  @override
  ConsumerState<SpellPickerPage> createState() => _SpellPickerPageState();
}

class _SpellPickerPageState extends ConsumerState<SpellPickerPage> with SpellPickerLoader {
  @override
  void initState() {
    super.initState();
    reset();
  }

  @override
  void dispose() {
    disposeLoader();
    super.dispose();
  }

  String _doneLabel(Dnd5eLocalizations l) => picked.isEmpty
      ? l.spellPickerDone
      : widget.limit == null
      ? l.spellPickerAdd(picked.length)
      : l.spellPickerAddLimited(picked.length, widget.limit!);

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title ?? l.spellPickerTitle),
        actions: [
          TextButton(
            key: const Key('spell-picker-done'),
            onPressed: () => Navigator.of(context).pop<List<CharacterSpell>>(picked),
            child: Text(_doneLabel(l)),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                if (widget.classes.length > 1)
                  DropdownButtonFormField<String>(
                    style: controlTextStyle(context),
                    key: const Key('spell-picker-class'),
                    initialValue: pickedClass.classIndex,
                    decoration: InputDecoration(labelText: l.spellPickerClass),
                    items: [
                      for (final c in widget.classes)
                        DropdownMenuItem(
                          value: c.classIndex,
                          child: Text(classLabelOf(c.classIndex, c.className)),
                        ),
                    ],
                    onChanged: (value) {
                      pickedClass = widget.classes.firstWhere((c) => c.classIndex == value);
                      reset();
                    },
                  ),
                const SizedBox(height: 8),
                TextField(
                  key: const Key('spell-picker-search'),
                  controller: searchController,
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    labelText: l.spellPickerSearch,
                    prefixIcon: const Icon(Icons.search),
                  ),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int?>(
                  style: controlTextStyle(context),
                  key: const Key('spell-picker-level'),
                  initialValue: levelFilter,
                  decoration: InputDecoration(labelText: l.spellPickerLevel),
                  items: [
                    DropdownMenuItem<int?>(value: null, child: Text(l.spellPickerAllLevels)),
                    for (var level = widget.minLevel; level <= maxLevel; level++)
                      DropdownMenuItem<int?>(value: level, child: Text(spellLevelLabel(l, level))),
                  ],
                  onChanged: (value) {
                    levelFilter = value;
                    reset();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: SpellPickerResults(
              error: error,
              loading: loading,
              items: items,
              hasMore: hasMore,
              chosen: widget.chosen,
              isPicked: isPicked,
              onRetry: reset,
              onLoadMore: loadMore,
              onToggle: toggle,
            ),
          ),
        ],
      ),
    );
  }
}
