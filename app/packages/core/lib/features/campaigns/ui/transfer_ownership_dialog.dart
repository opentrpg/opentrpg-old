import 'package:material_ui/material_ui.dart';

import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../domain/campaign_models.dart';
import 'member_error.dart';

typedef TransferData = ({Member to, CampaignRole previousOwnerRole});

class TransferOwnershipDialog extends StatefulWidget {
  const TransferOwnershipDialog({
    super.key,
    required this.candidates,
    required this.onSubmit,
    required this.gm,
  });

  final List<Member> candidates;

  final String gm;

  final Future<void> Function(TransferData data) onSubmit;

  @override
  State<TransferOwnershipDialog> createState() => _TransferOwnershipDialogState();
}

class _TransferOwnershipDialogState extends State<TransferOwnershipDialog> {
  Member? _selected;
  CampaignRole _keptRole = CampaignRole.dm;
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    final data = (to: _selected!, previousOwnerRole: _keptRole);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(data);
      if (mounted) Navigator.of(context).pop<TransferData>(data);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = describeMemberError(
          error,
          byStatus: {400: context.l10n.transferOwnershipBadTarget},
        );
      });
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.candidates.isNotEmpty) _selected = widget.candidates.first;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (widget.candidates.isEmpty) {
      return AlertDialog(
        title: Text(l10n.transferOwnershipTitle),
        content: Text(l10n.transferOwnershipNoMembers),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.transferOwnershipClose),
          ),
        ],
      );
    }
    return AlertDialog(
      title: Text(l10n.transferOwnershipTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<Member>(
              style: controlTextStyle(context),
              key: const Key('transfer-member'),
              initialValue: _selected,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.transferOwnershipNewOwner),
              items: [
                for (final m in widget.candidates)
                  DropdownMenuItem(
                    value: m,
                    child: Text(
                      '${m.displayName} (${m.role.labelIn(l10n, widget.gm)})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (value) => setState(() {
                _selected = value;
                _error = null;
              }),
            ),
            const SizedBox(height: 16),
            Text(l10n.transferOwnershipMyRole),
            const SizedBox(height: 8),
            SegmentedButton<CampaignRole>(
              key: const Key('transfer-role'),
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: CampaignRole.dm,
                  label: Text(CampaignRole.dm.labelIn(l10n, widget.gm)),
                ),
                ButtonSegment(
                  value: CampaignRole.player,
                  label: Text(CampaignRole.player.labelIn(l10n, widget.gm)),
                ),
              ],
              selected: {_keptRole},
              onSelectionChanged: (selection) => setState(() => _keptRole = selection.first),
            ),
            if (_error != null) ...[
              const SizedBox(height: 16),
              InlineMemberError(key: const Key('transfer-error'), message: _error!),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.transferOwnershipCancel),
        ),
        FilledButton(
          key: const Key('transfer-submit'),
          onPressed: _selected == null || _busy ? null : _submit,
          child: Text(l10n.transferOwnershipSubmit),
        ),
      ],
    );
  }
}
