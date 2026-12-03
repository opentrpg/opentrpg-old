import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/files/authenticated_image.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../party_models.dart';

class PartyMemberPortrait extends StatelessWidget {
  const PartyMemberPortrait({super.key, required this.member, required this.accent});

  final PartyMember member;
  final Color accent;

  static const _size = 36.0;
  static const _ring = 2.0;

  @override
  Widget build(BuildContext context) {
    final url = member.portraitUrl;
    final initial = member.name.isEmpty ? '?' : member.name[0].toUpperCase();
    return SizedBox(
      width: _size + 2 * _ring,
      height: _size + 2 * _ring,
      child: DecoratedBox(
        key: Key('party-ring-${member.id}'),
        decoration: ShapeDecoration(
          shape: CircleBorder(
            side: BorderSide(color: context.tokens.rune, width: _ring),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(_ring),
          child: ClipOval(
            child: url == null
                ? ColoredBox(
                    color: context.tokens.stoneRaised,
                    child: Center(
                      child: Text(initial, style: TextStyle(color: accent, fontSize: 16)),
                    ),
                  )
                : AuthenticatedImage(url: url, width: _size, height: _size, compact: true),
          ),
        ),
      ),
    );
  }
}
