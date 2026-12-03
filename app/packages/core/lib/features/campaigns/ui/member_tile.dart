import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../domain/campaign_models.dart';

enum MemberAction { changeRole, remove }

class MemberTile extends StatelessWidget {
  const MemberTile({
    super.key,
    required this.member,
    required this.isSelf,
    required this.canChangeRole,
    required this.canRemove,
    required this.onAction,
    required this.gm,
  });

  final Member member;
  final bool isSelf;
  final bool canChangeRole;
  final bool canRemove;
  final ValueChanged<MemberAction> onAction;
  final String gm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListTile(
      key: Key('member-${member.userId}'),
      leading: CircleAvatar(
        child: Text(member.displayName.isEmpty ? '?' : member.displayName[0].toUpperCase()),
      ),
      title: Text(isSelf ? l10n.membersYou(member.displayName) : member.displayName),
      subtitle: Text(member.email),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Chip(
            label: Text(member.role.labelIn(l10n, gm)),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
          ),
          if (canChangeRole || canRemove)
            PopupMenuButton<MemberAction>(
              key: Key('member-menu-${member.userId}'),
              onSelected: onAction,
              itemBuilder: (_) => [
                if (canChangeRole)
                  PopupMenuItem(
                    value: MemberAction.changeRole,
                    child: Text(l10n.membersChangeRole),
                  ),
                if (canRemove)
                  PopupMenuItem(value: MemberAction.remove, child: Text(l10n.membersRemove)),
              ],
            ),
        ],
      ),
    );
  }
}
