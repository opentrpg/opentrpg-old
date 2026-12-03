import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_dnd5e/characters/models.dart' show OpenSeatVehicle;
import 'package:opentrpg_dnd5e/characters/repository/entity_api.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/character_fakes.dart';
import 'helpers/fakes_auth.dart';
import 'helpers/item_fakes.dart';

class FakeEntityRepository implements EntityRepository {
  final List<Invocation> calls = [];
  Object? error;
  List<OpenSeatVehicle> seats = const [];

  @override
  Future<List<OpenSeatVehicle>> openSeats(String campaignId) async => seats;

  List<String> get names => [for (final c in calls) c.memberName.toString().split('"')[1]];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation);
    final failure = error;
    return failure == null ? Future<void>.value() : Future<void>.error(failure);
  }
}

Map<String, dynamic> vehicleJson({
  String status = 'active',
  bool windowOpen = true,
  List<Map<String, dynamic>> pilots = const [],
  Map<String, bool>? permissions,
}) => {
  'id': 'e1',
  'ownerCharacterId': 'ch1',
  'key': 'coloso-ejemplo',
  'kind': 'vehicle',
  'name': 'Coloso de ejemplo',
  'hitPointsCurrent': status == 'active' ? 30 : 0,
  'hitPointsMax': 40,
  'temporaryHitPoints': 0,
  'armorClass': 15,
  'size': 'Large',
  'speeds': {'walk': 35},
  'status': status,
  'quickRepair': false,
  'statusText': status == 'active' ? null : 'Inactive: it cannot move or attack.',
  'types': ['construct'],
  'healingExcluded': true,
  'seats': [
    {
      'key': 'mando',
      'role': 'pilot',
      'count': 1,
      'free': pilots.isEmpty ? 1 : 0,
      'sizes': ['Small', 'Medium'],
      'available': true,
      'enterCostLabel': 'half movement',
      'exitCostLabel': 'half movement',
      'coverFromOutside': true,
      'coverText': 'Not a valid target from outside.',
      'occupants': pilots,
    },
    {
      'key': 'banco',
      'role': 'passenger',
      'count': 1,
      'free': 1,
      'fromLevel': 10,
      'available': false,
      'enterCostLabel': 'action',
      'exitCostLabel': 'action',
      'occupants': <Object>[],
    },
  ],
  'sharedDamage': [
    {'role': 'pilot', 'fraction': '1/2'},
  ],
  'repairs': {
    'quickTime': '1 minute',
    'quickLabel': 'half speed until damaged',
    'shortRestHitDice': true,
    'longRestFull': true,
  },
  'replacement': {'totalText': '400 gp', 'text': null},
  'order': {
    'orders': [
      {'key': 'wait', 'label': 'Wait'},
      {'key': 'follow', 'label': 'Follow'},
    ],
    'followMaxDistance': 30,
    'current': 'wait',
    'currentText': 'Waits where it is.',
  },
  'slots': [
    {
      'key': 'brazo',
      'name': 'Brazo',
      'count': 2,
      'allowed': {
        'kinds': ['weapon'],
        'categories': ['martial'],
      },
      'wieldAs': 'twoHanded',
      'reloadLabels': ['reload: action'],
      'items': [
        {'itemId': 'w1', 'name': 'Mazo de ejemplo', 'enhancementName': null},
      ],
    },
  ],
  'changeWindow': 'longRest',
  'slotWindowOpen': windowOpen,
  'permissions':
      permissions ??
      {'canRepair': true, 'canSeat': true, 'canInstall': windowOpen, 'canToggle': true},
  'toggles': [
    {'key': 'plegado', 'name': 'Plegado', 'on': false, 'size': 'Medium', 'blocksEntering': true},
  ],
  'upgrades': [
    {'index': 'cabina-ejemplo', 'name': 'Cabina', 'level': 3, 'installedEnhancement': false},
    {
      'index': 'acople-ejemplo',
      'name': 'Acople',
      'level': 14,
      'installedEnhancement': true,
      'enhancementText': 'Hits harder.',
      'resource': {'used': 0, 'max': 1, 'recharge': 'ShortRest'},
    },
  ],
};

const ilsaPilot = {
  'characterId': 'ch1',
  'name': 'Ilsa',
  'seatKey': 'mando',
  'role': 'pilot',
  'coverFromOutside': true,
};

CharacterDetail entityCharacter({Map<String, dynamic>? vehicle, bool inside = false}) {
  final entity = vehicle ?? vehicleJson(pilots: inside ? [ilsaPilot] : const []);
  return CharacterDetail.fromJson({
    ...makeCharacterJson(name: 'Ilsa', status: 'Active'),
    'entities': [entity],
    if (inside)
      'occupancy': {
        'entityId': 'e1',
        'ownerCharacterId': 'ch1',
        'seatKey': 'mando',
        'role': 'pilot',
        'coverFromOutside': true,
        'coverText': 'Not a valid target from outside.',
        'entity': entity,
      },
  });
}

Future<void> pumpEntityWidget(
  WidgetTester tester,
  Widget child, {
  required FakeEntityRepository entities,
  FakeInventoryRepository? inventory,
  bool online = true,
  ThemeData? theme,
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        entityRepositoryProvider.overrideWithValue(entities),
        inventoryRepositoryProvider.overrideWithValue(inventory ?? FakeInventoryRepository()),
        canWriteProvider.overrideWithValue(online),
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        ...overrides,
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.dark(),
        localizationsDelegates: [Dnd5eLocalizations.delegate, ...coreLocalizationsDelegates],
        home: Scaffold(
          body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: child),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
