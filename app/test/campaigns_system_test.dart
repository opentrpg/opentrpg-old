import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

void main() {
  group('sistema de juego', () {
    test('sin systemId en la respuesta la campaña usa el sistema por defecto del anfitrión', () {
      final json = <String, dynamic>{
        'id': 'c1',
        'name': 'Antigua',
        'description': '',
        'ownerId': 'u1',
        'ownerDisplayName': 'Usuario Demo',
        'myRole': 'Owner',
        'memberCount': 1,
        'createdAt': '2026-01-01T00:00:00Z',
      };
      expect(CampaignSummary.fromJson(json).systemId, '');
      expect(
        CampaignDetail.fromJson({
          ...json,
          'members': <dynamic>[],
          'updatedAt': '2026-01-01T00:00:00Z',
        }).systemId,
        '',
      );
      expect(CampaignSummary.fromJson({...json, 'systemId': 'otro'}).systemId, 'otro');
    });

    test('el nombre de un sistema desconocido es su id', () {
      expect(gameSystemName(const [dnd5eGameSystem], 'dnd5e'), 'Dungeons & Dragons 5e (SRD 5.1)');
      expect(gameSystemName(null, 'dnd5e'), 'dnd5e');
      expect(
        gameSystemName(null, 'dnd5e', fallback: const [dnd5eGameSystem]),
        dnd5eGameSystem.name,
      );
      expect(gameSystemName(const [dnd5eGameSystem], 'gurps'), 'gurps');
    });

    testWidgets('la vista General muestra el sistema de la campaña', (tester) async {
      await pumpRealApp(tester, location: '/campaigns/c1/general');

      expect(
        tester.widget<Text>(find.byKey(const Key('campaign-system'))).data,
        'Game system: Dungeons & Dragons 5e (SRD 5.1)',
      );
    });
  });
}
