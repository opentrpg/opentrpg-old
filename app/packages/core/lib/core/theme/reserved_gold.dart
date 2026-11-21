import 'package:flutter/widgets.dart';

/// Why a piece of the screen may wear the gold ([AppTokens.oldGold]).
enum GoldReason {
  /// Something waits for your decision (requests to approve, a rest asked
  /// for, an invitation, unread notices).
  pending,

  /// It is your turn or your resource of the turn (inspiration).
  turn,

  /// The brand: the "rol de mesa" annotation of the logotype, whose glitter
  /// is the same as the resin's.
  brand,
}

/// Marks [child] as one of the few places allowed to paint the gold: the
/// gold is reserved for "espera tu decisión" and "es tu turno" (DESIGN.md,
/// The Reserved Gold Rule). It draws nothing; tests walk the widget tree and
/// expect every golden element to sit under one of these.
class ReservedGold extends StatelessWidget {
  const ReservedGold({super.key, required this.reason, required this.child});

  final GoldReason reason;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
