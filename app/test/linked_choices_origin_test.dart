import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/summary_tab.dart';

import 'first_class_choices_fixtures.dart';
import 'pending_sequence_fixtures.dart';
import 'linked_choices_fixtures.dart';

const _guild = 'class.gremio';
const _school = 'class.vinculos-ejemplo-gremio-marea/escuela';
const _style = 'class.vinculos-ejemplo-gremio-marea/estilo';

Finder _option(String key, String index) =>
    find.byKey(Key('origin-option-$key-vinculos-ejemplo-$index'));

void main() {
  testWidgets('first class choices filter a within choice by the linked answer', (tester) async {
    final characters = await firstClassToBackground(tester, choices: linkedOriginChoicesJson());
    await firstClassNext(tester);
    await firstClassTap(tester, _option(_guild, 'gremio-marea'));
    expect(find.text('Choose «escuela» first.'), findsOneWidget);
    expect(_option(_style, 'estilo-ola'), findsNothing);

    await firstClassTap(tester, _option(_school, 'escuela-marea'));
    expect(find.text('Only the options under your answer in «escuela».'), findsOneWidget);
    expect(_option(_style, 'estilo-brasa'), findsNothing);
    await firstClassTap(tester, _option(_style, 'estilo-ola'));
    await firstClassTap(tester, _option(_school, 'escuela-ceniza'));
    await firstClassTap(tester, _option(_style, 'estilo-humo'));
    await firstClassNext(tester);

    expect(characters.originSaves.single, [
      {
        'key': _guild,
        'selected': ['vinculos-ejemplo-gremio-marea'],
      },
      {
        'key': _school,
        'selected': ['vinculos-ejemplo-escuela-ceniza'],
      },
      {
        'key': _style,
        'selected': ['vinculos-ejemplo-estilo-humo'],
      },
    ]);
  });

  testWidgets('the sheet names a choice whose linked choice changed', (tester) async {
    final invalid = linkedInvalidChoiceJson();
    expect(InvalidChoice.fromJson(invalid).linkedChanged, isTrue);
    final character = CharacterDetail.fromJson(sequenceCharacter(invalid: [invalid]));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: SummaryTab(character: character)),
      ),
    );
    expect(find.text('There are choices whose linked choice changed'), findsOneWidget);
    expect(
      find.text(
        'Estilo de la ola: The choice this one depends on changed, and this option is not under the new answer.',
      ),
      findsOneWidget,
    );
  });
}
