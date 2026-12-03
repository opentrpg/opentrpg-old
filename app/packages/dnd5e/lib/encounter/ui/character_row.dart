import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/files/authenticated_image.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';

import '../../characters/domain/class_theme.dart';
import '../../characters/models.dart' show classesLabel;
import '../../l10n/dnd5e_l10n.dart';
import '../../session/party_models.dart';
import '../../session/ui/dm/party_roster.dart' show HpBar;

class CharacterRow extends ConsumerWidget {
  const CharacterRow({
    super.key,
    required this.member,
    required this.fighting,
    required this.onAdd,
  });

  final PartyMember member;
  final bool fighting;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final m = member;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final classIndex = mainClassIndexOf(m.classes);
    final accent = classAccent(context, ref, classIndex);
    final l = context.l5e;
    final classes = m.classes.isEmpty ? l.charactersWindowNoClass : classesLabel(m.classes);
    final who = m.ownerUserId == null
        ? l.charactersWindowNpc
        : (m.ownerDisplayName ?? l.charactersWindowPlayer);
    return InkWell(
      key: Key('characters-window-${m.id}'),
      onTap: () => openLocation(context, AppRoutes.character(m.id), newTab: true),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            CharacterPortrait(member: m, accent: accent),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          m.name,
                          style: theme.textTheme.titleSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        '${m.hitPointsCurrent}/${m.hitPointsMax}',
                        style: theme.textTheme.labelLarge
                            ?.merge(AppTypography.numeric)
                            .copyWith(color: HpBar.isLow(m) ? tokens.bloodText : null),
                      ),
                    ],
                  ),
                  Text(
                    l.charactersWindowSubtitle(who, classes, m.level),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: accent),
                  ),
                  const SizedBox(height: 4),
                  HpBar(member: m),
                ],
              ),
            ),
            SizedBox(
              width: 44,
              child: fighting
                  ? Tooltip(
                      message: l.charactersWindowFighting,
                      child: AppIcon(
                        AppIcons.sword,
                        key: Key('characters-window-fighting-${m.id}'),
                        size: 18,
                        color: tokens.boneMuted,
                      ),
                    )
                  : OfflineAware(
                      builder: (context, canWrite) => IconButton(
                        key: Key('characters-window-add-${m.id}'),
                        tooltip: l.charactersWindowAdd,
                        onPressed: canWrite ? onAdd : null,
                        icon: const Icon(Icons.add),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class CharacterPortrait extends StatelessWidget {
  const CharacterPortrait({super.key, required this.member, required this.accent});

  final PartyMember member;
  final Color accent;

  static const size = 36.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final url = member.portraitUrl;
    final initials = member.name
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .take(2)
        .map((w) => w[0].toUpperCase())
        .join();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(shape: BoxShape.circle, color: accent),
      child: ClipOval(
        child: url == null
            ? ColoredBox(
                color: tokens.stoneRaised,
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: tokens.bone,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      height: 1,
                    ),
                  ),
                ),
              )
            : AuthenticatedImage(url: url, width: size - 4, height: size - 4, compact: true),
      ),
    );
  }
}
