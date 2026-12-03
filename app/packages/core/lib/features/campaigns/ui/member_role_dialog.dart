import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../domain/campaign_models.dart';
import 'member_error.dart';

class MemberRoleDialog extends StatefulWidget {
  const MemberRoleDialog({
    super.key,
    required this.member,
    required this.onSubmit,
    required this.gm,
  });

  final Member member;
  final String gm;
  final Future<void> Function(CampaignRole role) onSubmit;

  @override
  State<MemberRoleDialog> createState() => MemberRoleDialogState();
}

class MemberRoleDialogState extends State<MemberRoleDialog> {
  bool _busy = false;
  String? _error;

  Future<void> _choose(CampaignRole role) async {
    if (role == widget.member.role) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(role);
      if (mounted) Navigator.of(context).pop(role);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = describeMemberError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) => SimpleDialog(
    title: Text(context.l10n.membersRoleOf(widget.member.displayName)),
    children: [
      for (final r in const [CampaignRole.dm, CampaignRole.player])
        SimpleDialogOption(
          key: Key('member-role-${r.apiValue}'),
          onPressed: _busy ? null : () => _choose(r),
          child: Row(
            children: [
              Icon(r == widget.member.role ? Icons.radio_button_checked : Icons.radio_button_off),
              const SizedBox(width: 12),
              Text(r.labelIn(context.l10n, widget.gm)),
            ],
          ),
        ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
          child: InlineMemberError(key: const Key('member-role-error'), message: _error!),
        ),
    ],
  );
}
