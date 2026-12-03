import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/widgets.dart';

enum AppIcons {
  barbarian('barbarian', Icons.sports_martial_arts),
  bard('bard', Icons.music_note),
  cleric('cleric', Icons.church),
  druid('druid', Icons.eco),
  fighter('fighter', Icons.shield),
  monk('monk', Icons.self_improvement),
  paladin('paladin', Icons.security),
  ranger('ranger', Icons.park),
  rogue('rogue', Icons.visibility_off),
  sorcerer('sorcerer', Icons.local_fire_department),
  warlock('warlock', Icons.remove_red_eye),
  wizard('wizard', Icons.auto_fix_high),
  dice('dice', Icons.casino),
  heart('heart', Icons.favorite),
  shield('shield', Icons.shield_outlined),
  scroll('scroll', Icons.description),
  potion('potion', Icons.science),
  campfire('campfire', Icons.local_fire_department_outlined),
  moon('moon', Icons.nightlight),
  sun('sun', Icons.wb_sunny),
  anvil('anvil', Icons.hardware),
  sword('sword', Icons.gavel),
  spellbook('spellbook', Icons.menu_book),
  map('map', Icons.map),
  castle('castle', Icons.castle),
  treasure('treasure', Icons.inventory_2),
  skull('skull', Icons.dangerous),
  envelope('envelope', Icons.mail),
  crown('crown', Icons.workspace_premium),
  hood('hood', Icons.person),
  compass('compass', Icons.explore),
  sparkles('sparkles', Icons.auto_awesome),
  backpack('backpack', Icons.backpack),
  coins('coins', Icons.monetization_on),
  calendar('calendar', Icons.calendar_month),
  book('book', Icons.book),
  quill('quill', Icons.edit),
  users('users', Icons.groups),
  bow('bow', Icons.north_east),
  staff('staff', Icons.auto_fix_normal),
  flame('flame', Icons.whatshot),
  bolt('bolt', Icons.bolt),
  eye('eye', Icons.visibility),

  chains('chains', Icons.link),

  seal('seal', Icons.verified),
  rune('rune', Icons.token),
  levelUp('levelUp', Icons.arrow_upward),

  arrowRight('arrowRight', Icons.arrow_forward),

  drop('drop', Icons.water_drop),

  splash('splash', Icons.bloodtype),
  gear('gear', Icons.settings),

  anchor('anchor', Icons.anchor),
  clock('clock', Icons.schedule),

  screen('screen', Icons.tv),
  cast('cast', Icons.cast),
  hand('hand', Icons.pan_tool_outlined),
  pin('pin', Icons.add_location_alt_outlined),
  fog('fog', Icons.cloud_outlined),
  undo('undo', Icons.undo),
  bell('bell', Icons.notifications_none);

  const AppIcons(this.file, this.fallback);

  final String file;

  final IconData fallback;

  String get assetPath => 'assets/icons/$file.svg';
}
