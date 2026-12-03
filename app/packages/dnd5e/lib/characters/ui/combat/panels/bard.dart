import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../ui/action_type.dart';
import 'panel_support.dart';

String bardicInspirationDie(int level) => level >= 15
    ? 'd12'
    : level >= 10
    ? 'd10'
    : level >= 5
    ? 'd8'
    : 'd6';

String? songOfRestDie(int level) => level < 2
    ? null
    : level >= 17
    ? 'd12'
    : level >= 13
    ? 'd10'
    : level >= 9
    ? 'd8'
    : 'd6';

const bardPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) {
  final die =
      findResource(panel.character, 'bardic-inspiration')?.dice ??
      bardicInspirationDie(panel.level);
  return [
    PanelText(
      builder: (context, l) => ClassResourceActionRow(
        panel: panel,
        resourceKey: 'bardic-inspiration',
        title: featureLabel('bardic-inspiration'),
        original: featureOriginal('bardic-inspiration'),
        featureIndex: 'bardic-inspiration-d6',
        actionKind: ActionKind.bonusAction,
        actionKey: 'bard-inspire',
        buttonLabel: l.bardInspire(die),
        icon: AppIcons.bard,
        success: l.bardInspired(die),
        description: l.bardInspirationDescription(die),
        extra: [Text(l.bardInspirationDie(die), key: const Key('bard-inspiration-die'))],
      ),
    ),
  ];
}

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) {
  final song = songOfRestDie(panel.level);
  return [
    if (song != null)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('bard-song-of-rest'),
          icon: AppIcons.bard,
          title: featureLabel('song-of-rest'),
          original: featureOriginal('song-of-rest'),
          featureIndex: 'song-of-rest-d6',
          text: l.bardSongOfRest(song),
        ),
      ),
  ];
}
