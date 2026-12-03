import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';

void main() {
  test('a choice with nothing to choose sends no answer, whatever was picked before', () {
    final state = WizardState(
      originPlan: OriginChoices.fromJson(
        makeOriginChoicesJson([
          makeOriginChoiceJson(key: 'background.skills.guardia.instead', choose: 0),
          makeOriginChoiceJson(key: 'race.skills'),
        ]),
      ),
      originAnswers: const {
        'background.skills.guardia.instead': OriginAnswer(picks: ['insight']),
        'race.skills': OriginAnswer(picks: ['perception']),
      },
    );

    expect(state.originChoiceError(state.originChoices.first), isNull);
    final answers = {for (final a in state.toOriginAnswers()) a.key: a.selected};
    expect(answers.keys, ['race.skills']);
    expect(answers['race.skills'], ['perception']);
  });
}
