import 'package:flutter/widgets.dart';

enum GoldReason { pending, turn, active, brand }

class ReservedGold extends StatelessWidget {
  const ReservedGold({super.key, required this.reason, required this.child});

  final GoldReason reason;
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
