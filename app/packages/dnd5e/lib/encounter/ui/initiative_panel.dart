import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../encounter_models.dart';
import 'combatant_row.dart';

export 'combatant_row.dart';

class InitiativeList extends StatefulWidget {
  const InitiativeList({
    super.key,
    required this.encounter,
    required this.combatants,
    required this.selected,
    required this.onSelect,
    required this.onEditInitiative,
    this.onContextMenu,
  });

  final Encounter encounter;

  final List<Combatant> combatants;
  final Set<String> selected;
  final void Function(Combatant combatant, SelectMode mode) onSelect;
  final ValueChanged<Combatant> onEditInitiative;

  final void Function(Combatant combatant, Offset position)? onContextMenu;

  @override
  State<InitiativeList> createState() => _InitiativeListState();
}

class _InitiativeListState extends State<InitiativeList> {
  final _scroll = ScrollController();
  final _activeKey = GlobalKey();
  String _shown = '';
  double? _height;

  String get _turn =>
      [widget.encounter.activeCombatantId, for (final c in widget.combatants) c.id].join('|');

  @override
  void initState() {
    super.initState();
    _revealSoon();
  }

  @override
  void didUpdateWidget(InitiativeList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_turn != _shown) _revealSoon();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _revealSoon() {
    _shown = _turn;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _reveal() {
    final row = _activeKey.currentContext?.findRenderObject();
    if (!mounted || row == null || !_scroll.hasClients) return;
    final viewport = RenderAbstractViewport.maybeOf(row);
    if (viewport == null) return;
    final position = _scroll.position;
    final top = viewport.getOffsetToReveal(row, 0).offset;
    final bottom = viewport.getOffsetToReveal(row, 1).offset;
    final target = position.pixels > top
        ? top
        : position.pixels < bottom
        ? bottom
        : null;
    if (target == null) return;
    _scroll.animateTo(
      target.clamp(position.minScrollExtent, position.maxScrollExtent),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.encounter.activeCombatantId;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxHeight != _height) {
          _height = constraints.maxHeight;
          WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
        }
        return _list(active);
      },
    );
  }

  Widget _list(String? active) {
    return SingleChildScrollView(
      key: const Key('initiative-list'),
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in widget.combatants)
            Padding(
              key: c.id == active ? _activeKey : ValueKey(c.id),
              padding: const EdgeInsets.only(bottom: 4),
              child: CombatantRow(
                combatant: c,
                active: c.id == active,
                selected: widget.selected.contains(c.id),
                onSelect: (mode) => widget.onSelect(c, mode),
                onEditInitiative: () => widget.onEditInitiative(c),
                onContextMenu: widget.onContextMenu == null
                    ? null
                    : (p) => widget.onContextMenu!(c, p),
              ),
            ),
        ],
      ),
    );
  }
}
