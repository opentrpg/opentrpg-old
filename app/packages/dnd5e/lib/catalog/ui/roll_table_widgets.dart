import 'package:material_ui/material_ui.dart';

import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_core/features/dice/ui/roll_input_button.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart';

class RollTableLookup extends StatefulWidget {
  const RollTableLookup({super.key, required this.table, this.autofocus = false});

  final RollTable table;
  final bool autofocus;

  @override
  State<RollTableLookup> createState() => _RollTableLookupState();
}

class _RollTableLookupState extends State<RollTableLookup> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final table = widget.table;
    final text = _input.text.trim();
    final roll = table.parseRoll(text);
    final entry = roll == null ? null : table.entryFor(roll);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const Key('roll-table-input'),
          controller: _input,
          autofocus: widget.autofocus,
          keyboardType: TextInputType.number,
          maxLength: 3,
          decoration: InputDecoration(
            labelText: l.catalogRollTableRoll(table.dice),
            helperText: table.faces == 100 ? l.catalogRollTableZeroIsHundred : null,
            counterText: '',
            suffixIcon: RollInputButton(
              key: const Key('roll-table-dice'),
              expression: '1d${table.faces}',
              label: table.name,
              onRolled: (total, _) => setState(() => _input.text = '$total'),
            ),
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 8),
        if (text.isNotEmpty && roll == null)
          Text(
            l.catalogRollTableTypeResult(table.faces),
            key: const Key('roll-table-error'),
            style: TextStyle(color: theme.colorScheme.error),
          )
        else if (roll != null)
          Card(
            key: const Key('roll-table-result'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry == null
                        ? l.catalogRollTableResult(roll)
                        : l.catalogRollTableResultRange(roll, entry.range),
                    style: theme.textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  SelectableText(entry?.text ?? l.catalogRollTableNoEntry),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

Future<void> showRollTableSheet(BuildContext context, RollTable table) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          key: const Key('roll-table-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(table.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            RollTableLookup(table: table, autofocus: true),
          ],
        ),
      ),
    );

class RollTablePage extends StatefulWidget {
  const RollTablePage({super.key, required this.table});

  final RollTable table;

  @override
  State<RollTablePage> createState() => _RollTablePageState();
}

class _RollTablePageState extends State<RollTablePage> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final table = widget.table;
    final search = _search.trim().toLowerCase();
    final entries = [
      for (final e in table.entries)
        if (search.isEmpty || e.text.toLowerCase().contains(search) || e.range == search) e,
    ];
    return Scaffold(
      appBar: AppBar(title: NameWithSource(table.name, table.source)),
      body: ListView(
        key: const Key('roll-table-page'),
        padding: const EdgeInsets.all(16),
        children: [
          RollTableLookup(table: table),
          const SizedBox(height: 16),
          TextField(
            key: const Key('roll-table-search'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: context.l5e.catalogRollTableSearch,
            ),
            onChanged: (value) => setState(() => _search = value),
          ),
          const SizedBox(height: 8),
          if (entries.isEmpty) Text(context.l5e.catalogRollTableNoMatch),
          for (final e in entries)
            ListTile(
              key: Key('roll-table-entry-${e.from}'),
              contentPadding: EdgeInsets.zero,
              leading: SizedBox(
                width: 64,
                child: Text(e.range, style: Theme.of(context).textTheme.labelLarge),
              ),
              title: Text(e.text),
            ),
        ],
      ),
    );
  }
}
