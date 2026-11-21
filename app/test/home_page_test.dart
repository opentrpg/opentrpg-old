import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/home/data/server_info_repository.dart';
import 'package:opentrpg_core/features/home/ui/home_page.dart';
import 'package:opentrpg_core/features/home/ui/profile_page.dart';
import 'package:opentrpg_core/features/session/data/models.dart' show DirectMessage;
import 'package:opentrpg_core/features/sessions/data/models.dart' show RsvpCounts;

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';
import 'helpers/session_fakes.dart';

Widget _app({required UserDto user, bool serverUp = true, Widget home = const HomePage()}) =>
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(user))),
        fakeCampaignsOverride,
        fakeServerConfigOverride(),
        if (serverUp)
          fakeServerInfoOverride
        else
          serverInfoProvider.overrideWith((ref) async => throw Exception('sin red')),
      ],
      child: MaterialApp(home: home),
    );

/// A campaign the user directs (c1, two players, one change request waiting)
/// and one they play (c2, with Thorin and two unread messages), and the next
/// session in [sessionCampaign].
AppFakes _homeFakes({String sessionCampaign = 'c2'}) => AppFakes(
  campaigns: FakeCampaignsRepository(
    campaigns: [
      makeCampaign(
        members: [
          makeMember(role: CampaignRole.owner),
          makeMember(userId: 'p2', displayName: 'Ana'),
          makeMember(userId: 'p3', displayName: 'Luis'),
        ],
      ),
      makeCampaign(id: 'c2', name: 'La Torre', myRole: CampaignRole.player),
    ],
  ),
  characters: FakeCharactersRepository(
    isDm: true,
    characters: [makeCharacterJson(campaignId: 'c2', status: 'Active')],
    requests: [makeChangeRequest()],
  ),
  messages: FakeMessagesRepository(
    messages: const [
      DirectMessage(id: 'm1', campaignId: 'c2', characterId: 'ch1', body: 'Hola'),
      DirectMessage(id: 'm2', campaignId: 'c2', characterId: 'ch1', body: 'Cuidado'),
    ],
  ),
  sessions: FakeSessionsRepository(
    sessions: [
      makeSession(
        number: 4,
        campaignId: sessionCampaign,
        campaignName: sessionCampaign == 'c1' ? 'La Mina Perdida' : 'La Torre',
        counts: const RsvpCounts(yes: 3, pending: 1),
      ),
    ],
  ),
);

void main() {
  group('Inicio', () {
    testWidgets('ya no muestra el pie del servidor: queda en Perfil › Servidor', (tester) async {
      await tester.pumpWidget(_app(user: makeUser()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('server-status')), findsNothing);
      expect(find.textContaining('Servidor:'), findsNothing);
      expect(find.textContaining('Conectado a'), findsNothing);
    });

    testWidgets('el cuerpo muestra la lista de campañas', (tester) async {
      await tester.pumpWidget(_app(user: makeUser()));
      await tester.pumpAndSettle();

      expect(find.text('Aún no tienes campañas'), findsOneWidget);
      expect(find.text('Nueva campaña'), findsOneWidget);
    });

    testWidgets('Tus campañas: tu personaje, "Diriges · N jugadores" y avisos en dorado', (
      tester,
    ) async {
      await pumpRealApp(tester, location: '/', fakes: _homeFakes());

      expect(find.text('Tus campañas'), findsOneWidget);
      expect(find.text('Diriges · 2 jugadores'), findsOneWidget);
      expect(find.text('Thorin'), findsOneWidget);
      final tokens = tester.element(find.byKey(const Key('campaign-c1'))).tokens;
      for (final (id, count) in [('c1', '1'), ('c2', '2')]) {
        final badge = find.byKey(Key('campaign-alerts-$id'));
        expect(find.descendant(of: badge, matching: find.text(count)), findsOneWidget);
        final box = tester.widget<Container>(
          find.descendant(of: badge, matching: find.byType(Container)),
        );
        expect((box.decoration! as BoxDecoration).color, tokens.oldGold);
        expect(find.descendant(of: badge, matching: find.byType(ReservedGold)), findsOneWidget);
      }
      expect(find.byTooltip('1 por aprobar'), findsOneWidget);
      expect(find.byTooltip('2 mensajes sin leer'), findsOneWidget);
    });

    testWidgets('la próxima sesión va arriba con confirmados y "Abrir a" el personaje', (
      tester,
    ) async {
      final router = await pumpRealApp(tester, location: '/', fakes: _homeFakes());

      final card = find.byKey(const Key('next-session-card'));
      expect(card, findsOneWidget);
      expect(
        tester.getTopLeft(card).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('campaign-c1'))).dy),
      );
      expect(find.textContaining('La Torre · Sesión 4'), findsOneWidget);
      expect(find.text('3 confirmados'), findsOneWidget);
      expect(find.text('Abrir a Thorin'), findsOneWidget);

      await tester.tap(find.byKey(const Key('next-session-open')));
      await tester.pumpAndSettle();
      expect(locationOf(router), AppRoutes.character('ch1'));
    });

    testWidgets('al DM la próxima sesión le ofrece "Abrir la mesa"', (tester) async {
      final router = await pumpRealApp(
        tester,
        location: '/',
        fakes: _homeFakes(sessionCampaign: 'c1'),
      );

      expect(find.text('Abrir la mesa'), findsOneWidget);
      await tester.tap(find.byKey(const Key('next-session-open')));
      await tester.pumpAndSettle();
      expect(locationOf(router), '/campaigns/c1/dm');
    });
  });

  group('Perfil', () {
    testWidgets('muestra nombre y rol, y oculta Usuarios a un User', (tester) async {
      await tester.pumpWidget(_app(user: makeUser(), home: const ProfilePage()));
      await tester.pumpAndSettle();

      expect(find.text('Usuario Demo'), findsOneWidget);
      expect(find.textContaining('· Usuario'), findsOneWidget);
      await revealProfileItem(tester, find.byKey(const Key('home-logout')));
      expect(find.text('Cerrar sesión'), findsOneWidget);
      expect(find.text('Usuarios'), findsNothing);
      expect(find.byKey(const Key('home-admin-content')), findsNothing);
    });

    testWidgets('da acceso a Personalización, Servidor y Atribuciones', (tester) async {
      await tester.pumpWidget(_app(user: makeUser(), home: const ProfilePage()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home-appearance')), findsOneWidget);
      await revealProfileItem(tester, find.byKey(const Key('home-server')));
      expect(find.text('Conectado a opentrpg-api v0.1.0'), findsOneWidget);
      await revealProfileItem(tester, find.byKey(const Key('home-attribution')));
      expect(find.text('Atribuciones'), findsOneWidget);
    });

    testWidgets('un Admin ve el acceso a Usuarios y Contenido', (tester) async {
      await tester.pumpWidget(
        _app(
          user: makeUser(displayName: 'Admin Demo', role: UserRole.admin),
          home: const ProfilePage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Administrador'), findsOneWidget);
      await revealProfileItem(tester, find.byKey(const Key('home-admin-content')));
      expect(find.text('Usuarios'), findsOneWidget);
      expect(find.byKey(const Key('home-admin-users')), findsOneWidget);
    });
  });
}
