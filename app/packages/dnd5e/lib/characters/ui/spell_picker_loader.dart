import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../catalog/data/catalog_repository.dart';
import '../../catalog/data/models.dart' show SpellSummary;
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'spell_picker_page.dart';

mixin SpellPickerLoader on ConsumerState<SpellPickerPage> {
  static const _pageSize = 50;

  final searchController = TextEditingController();
  final picked = <CharacterSpell>[];
  Timer? _debounce;
  late SpellPickerClass pickedClass = widget.classes.first;
  late int? levelFilter = widget.maxLevel != null && widget.maxLevel == widget.minLevel
      ? widget.minLevel
      : null;
  int maxLevel = 9;
  List<SpellSummary> items = [];
  int _page = 1;
  bool hasMore = false;
  bool loading = true;
  Object? error;
  int _generation = 0;

  CatalogRepository get _catalog => ref.read(catalogRepositoryProvider);

  void disposeLoader() {
    _debounce?.cancel();
    searchController.dispose();
  }

  Future<int> _maxSpellLevel(SpellPickerClass cls) async {
    try {
      final detail = await _catalog.classDetail(cls.classIndex);
      final level = detail.levels.where((l) => l.level == cls.level).firstOrNull;
      if (level == null) return 9;
      final highest = level.spellSlots.lastIndexWhere((s) => s > 0);
      return highest + 1;
    } catch (_) {
      return 9;
    }
  }

  Future<void> reset() async {
    final generation = ++_generation;
    setState(() {
      loading = true;
      error = null;
      items = [];
      _page = 1;
    });
    try {
      final highest = await _maxSpellLevel(pickedClass);
      if (generation != _generation || !mounted) return;
      maxLevel = widget.maxLevel == null ? highest : highest.clamp(0, widget.maxLevel!);
      if (levelFilter != null && levelFilter! > highest) levelFilter = null;
      await _fetch(generation, 1);
    } catch (e) {
      if (generation != _generation || !mounted) return;
      setState(() {
        error = e;
        loading = false;
      });
    }
  }

  Future<void> _fetch(int generation, int page) async {
    final result = await _catalog.spells(
      search: searchController.text,
      level: levelFilter,
      classIndex: pickedClass.classIndex,
      page: page,
      pageSize: _pageSize,
      campaignId: widget.campaignId,
    );
    if (generation != _generation || !mounted) return;
    setState(() {
      items = [
        ...items,
        ...result.items.where((s) => s.level <= maxLevel && s.level >= widget.minLevel),
      ];
      _page = page;
      hasMore = result.hasMore;
      loading = false;
    });
  }

  Future<void> loadMore() async {
    final generation = _generation;
    final before = items.length;
    while (mounted && generation == _generation && hasMore && items.length == before) {
      await _fetch(generation, _page + 1);
    }
  }

  void onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), reset);
  }

  bool isPicked(String index) => picked.any((s) => s.spellIndex == index);

  void toggle(SpellSummary spell) {
    setState(() {
      if (isPicked(spell.index)) {
        picked.removeWhere((s) => s.spellIndex == spell.index);
      } else if (widget.limit != null && picked.length >= widget.limit!) {
        showAppMessage(context, context.l5e.spellPickerLimit(widget.limit!));
      } else {
        picked.add(
          CharacterSpell(
            spellIndex: spell.index,
            classIndex: pickedClass.classIndex,
            name: spell.name,
            level: spell.level,
            category: spell.category,
            isPrepared: spell.level == 0,
          ),
        );
      }
    });
  }
}
