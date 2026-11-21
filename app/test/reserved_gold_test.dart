import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/characters/models.dart' show PendingRest, RestKind;
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/session/data/models.dart' show DirectMessage;
import 'package:opentrpg_core/features/sessions/data/models.dart' show RsvpCounts, RsvpStatus;

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';
import 'helpers/session_fakes.dart';

/// The Reserved Gold Rule (DESIGN.md): on the main screens, every element
/// painted in the gold ([AppTokens.oldGold] or its text variant) sits under a
/// [ReservedGold] marker, "espera tu decisión" or "es tu turno".

bool _sameRgb(Color? a, Color b) => a != null && a.r == b.r && a.g == b.g && a.b == b.b && a.a > 0;

/// Whether the widget of [element] paints one of [golds] through its own
/// properties (or, for a [Badge], through the badge theme).
bool _paintsGold(Element element, List<Color> golds) {
  final widget = element.widget;
  bool gold(Color? c) => golds.any((g) => _sameRgb(c, g));
  bool span(InlineSpan s) {
    if (s is! TextSpan) return false;
    return gold(s.style?.color) || (s.children ?? const []).any(span);
  }

  bool decoration(Decoration? d) =>
      d is BoxDecoration &&
      (gold(d.color) ||
          (d.border is Border &&
              [
                (d.border! as Border).top,
                (d.border! as Border).bottom,
              ].any((side) => gold(side.color))));

  return switch (widget) {
    AppIcon(:final color) => gold(color),
    Icon(:final color) => gold(color),
    RichText(:final text) => span(text),
    DecoratedBox(decoration: final d) => decoration(d),
    ColoredBox(:final color) => gold(color),
    Material(:final color, :final shape) =>
      gold(color) || (shape is OutlinedBorder && gold(shape.side.color)),
    Divider(:final color) => gold(color),
    Badge(:final backgroundColor, :final isLabelVisible) =>
      isLabelVisible && gold(backgroundColor ?? BadgeTheme.of(element).backgroundColor),
    _ => false,
  };
}

/// Fails with the widgets that paint the gold outside a [ReservedGold].
void _expectGoldOnlyWhereReserved(WidgetTester tester, String screen, {bool someGold = true}) {
  final tokens = tester.element(find.byType(Scaffold).first).tokens;
  final golds = [tokens.oldGold, tokens.oldGoldText];
  final golden = find.byElementPredicate((e) => _paintsGold(e, golds));
  final loose = [
    for (final element in golden.evaluate())
      if (element.findAncestorWidgetOfExactType<ReservedGold>() == null)
        element.widget.toStringShort(),
  ];
  expect(loose, isEmpty, reason: '$screen: dorado fuera de "pendiente" o "turno"');
  // The check found the golden elements it should (not a vacuous pass).
  if (someGold) expect(golden, findsWidgets, reason: screen);
}

AppFakes _fakes({required CampaignRole role}) => AppFakes(
  campaigns: FakeCampaignsRepository(
    campaigns: [
      makeCampaign(myRole: role),
      makeCampaign(
        id: 'c2',
        name: 'La Torre',
        myRole: role == CampaignRole.player ? CampaignRole.owner : CampaignRole.player,
      ),
    ],
  ),
  characters: FakeCharactersRepository(
    isDm: role.isAtLeastDm,
    characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
    requests: [makeChangeRequest()],
  ),
  party: FakePartyRepository(
    members: [
      makePartyMember(
        pendingRest: const PendingRest(id: 'rr1', kind: RestKind.short),
        pendingLevelUpTo: 4,
      ),
      makePartyMember(id: 'ch2', name: 'Elara', hitPointsCurrent: 5, classIndex: 'wizard'),
    ],
  ),
  restRequests: FakeRestRequestsRepository(requests: [makeRestRequest()]),
  messages: FakeMessagesRepository(
    messages: const [DirectMessage(id: 'm1', campaignId: 'c1', characterId: 'ch1', body: 'Hola')],
  ),
  sessions: FakeSessionsRepository(
    sessions: [
      makeSession(number: 4, myRsvp: RsvpStatus.maybe, counts: const RsvpCounts(yes: 2, maybe: 1)),
    ],
  ),
);

void main() {
  test('las insignias van en dorado con texto AA en los doce sets', () {
    for (final palette in AppPalette.values) {
      for (final brightness in Brightness.values) {
        final badge = AppTheme.build(brightness, palette: palette, activateFonts: false).badgeTheme;
        final tokens = palette.tokens(brightness);
        expect(badge.backgroundColor, tokens.oldGold, reason: '${palette.name} $brightness');
        expect(
          contrastRatio(badge.textColor!, tokens.oldGold),
          greaterThanOrEqualTo(4.5),
          reason: '${palette.name} $brightness',
        );
      }
    }
  });

  testWidgets('la insignia de Por aprobar va dentro de un ReservedGold', (tester) async {
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/dm',
      fakes: _fakes(role: CampaignRole.owner),
    );
    final badge = find.byKey(const Key('change-requests-badge'));
    expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
    expect(find.ancestor(of: badge, matching: find.byType(ReservedGold)), findsOneWidget);
  });

  for (final dark in [true, false]) {
    final mode = dark ? 'oscuro' : 'claro';
    ThemeData theme() => dark ? AppTheme.dark() : AppTheme.light();

    testWidgets('Inicio ($mode): el dorado solo en lo pendiente', (tester) async {
      await pumpRealApp(
        tester,
        location: '/',
        fakes: _fakes(role: CampaignRole.owner),
        theme: theme(),
      );
      expect(find.byKey(const Key('next-session-card')), findsOneWidget);
      _expectGoldOnlyWhereReserved(tester, 'Inicio');
    });

    testWidgets('Mesa del DM ($mode): el dorado solo en lo pendiente y el turno', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: _fakes(role: CampaignRole.owner),
        theme: theme(),
      );
      expect(find.byKey(const Key('dm-pending')), findsOneWidget);
      _expectGoldOnlyWhereReserved(tester, 'Mesa del DM');
    });

    testWidgets('Mi sesión ($mode): el dorado solo en lo pendiente y el turno', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/player',
        fakes: _fakes(role: CampaignRole.player),
        theme: theme(),
      );
      // Combat first (no decision waits there)…
      _expectGoldOnlyWhereReserved(tester, 'Mi sesión · Combate', someGold: false);
      // …then the session cards (the unread message waits for the player).
      await tester.tap(find.byKey(const Key('player-subview-detail')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('messages-unread-badge')), findsOneWidget);
      _expectGoldOnlyWhereReserved(tester, 'Mi sesión');
    });
  }
}
