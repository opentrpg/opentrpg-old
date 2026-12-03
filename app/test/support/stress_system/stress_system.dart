import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import 'stress_basics.dart';
import 'stress_items.dart';
import 'stress_rules.dart';
import 'stress_track.dart';


export 'stress_track.dart';

class StressSystem extends GameSystemUi with StressBasics, StressItems, StressRules {
  const StressSystem();

  @override
  String get id => 'stress';

  @override
  String get name => 'Stress';

  @override
  Widget combatView(
    BuildContext context,
    CharacterDetail character, {
    required bool canEdit,
    bool isDm = false,
    bool inSession = false,
    Widget? scrollingHeader,
  }) => Column(
    key: const Key('stress-combat'),
    children: [
      ?scrollingHeader,
      Expanded(
        child: ListView(children: [StressTrack(character: character)]),
      ),
    ],
  );

  @override
  List<SheetTab> detailTabs(
    CharacterDetail character, {
    required bool canEdit,
    bool isDm = false,
  }) => [
    SheetTab(
      id: 'track',
      icon: AppIcons.heart,
      label: 'Track',
      builder: (_) => StressTrack(character: character),
    ),
  ];

  @override
  List<CompendiumTab> compendiumTabs() => [
    CompendiumTab(
      id: 'stress',
      icon: AppIcons.book,
      label: 'Stress',
      builder: (_) => const Text('No entries'),
    ),
  ];

  @override
  Widget partyPanel(BuildContext context, String campaignId, {PartyColumnsBuilder? columns}) {
    const roster = Text('Crew', key: Key('stress-party'));
    return columns == null ? roster : columns(roster, const SizedBox.shrink());
  }
}
