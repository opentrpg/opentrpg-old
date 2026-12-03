import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'pending_sequence_fixtures.dart';

Map<String, dynamic> contentNotice(String type, String index, String name, String code) => {
  'replaceKey': 'replace.$index',
  'classIndex': type == 'spells' ? 'wizard' : null,
  'key': index,
  'level': 0,
  'kind': 'content',
  'setId': type,
  'item': {'index': index, 'name': name},
  'reason': code == 'content-removed'
      ? 'This content was removed from its pack in a new version.'
      : 'This content changed in a new version of its pack.',
  'code': code,
};

void main() {
  test('the detail reads the kind of each invalid choice', () {
    final c = CharacterDetail.fromJson(
      sequenceCharacter(
        invalid: [
          sequenceInvalidFeat(),
          contentNotice('races', 'brumas-nebulino', 'Nebulino', 'content-changed'),
        ],
      ),
    );
    expect(c.invalidChoices.map((i) => i.isContentNotice), [false, true]);
    expect(c.invalidChoices.last.contentRemoved, isFalse);
  });

  testWidgets('content notices list with their type, do not force a step and are acknowledged', (
    tester,
  ) async {
    final characters = FakeCharactersRepository(
      characters: [
        sequenceCharacter(
          invalid: [
            contentNotice('races', 'brumas-nebulino', 'Nebulino', 'content-changed'),
            contentNotice('spells', 'brumas-chispa', 'Chispa', 'content-removed'),
          ],
        ),
      ],
    );
    await pumpRealApp(
      tester,
      location: '/characters/ch1',
      fakes: AppFakes(characters: characters),
    );

    expect(find.byKey(const Key('invalid-choices-notice')), findsOneWidget);
    expect(find.text('A content pack update changed content this character uses'), findsOneWidget);
    expect(find.byKey(const Key('invalid-choices-open')), findsNothing);
    expect(
      find.text('Race · Nebulino: This content changed in a new version of its pack.'),
      findsOneWidget,
    );
    expect(
      find.text('Spell · Chispa: This content was removed from its pack in a new version.'),
      findsOneWidget,
    );
    expect(find.text('Remove or replace it in the spell list.'), findsOneWidget);
    expect(find.byKey(const Key('content-notice-ack-spells-brumas-chispa')), findsNothing);

    await sequenceTapKey(tester, 'content-notice-ack-races-brumas-nebulino');

    expect(characters.acknowledgedNotices, [('races', 'brumas-nebulino')]);
    expect(find.byKey(const Key('content-notice-races-brumas-nebulino')), findsNothing);
    expect(find.byKey(const Key('content-notice-spells-brumas-chispa')), findsOneWidget);
  });
}
