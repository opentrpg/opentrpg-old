import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/arrow_text.dart';
import '../../../../core/ui/offline_widgets.dart';
import '../../../../l10n/core_l10n.dart';

class DmPendingRows extends StatefulWidget {
  const DmPendingRows({super.key, required this.rows, required this.shown});

  final List<Widget> rows;
  final int shown;

  @override
  State<DmPendingRows> createState() => _DmPendingRowsState();
}

class _DmPendingRowsState extends State<DmPendingRows> {
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final rows = widget.rows;
    final more = rows.length > widget.shown;
    final visible = _all || !more ? rows : rows.take(widget.shown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (i, row) in visible.indexed) ...[if (i > 0) const Divider(height: 1), row],
        if (more)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('dm-pending-all'),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
              onPressed: () => setState(() => _all = !_all),
              child: Text(_all ? strings.sessionDmSeeLess : strings.sessionDmSeeAll(rows.length)),
            ),
          ),
      ],
    );
  }
}

class DmPendingRow extends StatelessWidget {
  const DmPendingRow({
    super.key,
    required this.icon,
    required this.title,
    required this.summary,
    required this.reviewKey,
    required this.approveKey,
    required this.onReview,
    required this.onApprove,
  });

  final AppIcons icon;
  final String title;
  final String summary;
  final Key reviewKey;
  final Key approveKey;
  final VoidCallback onReview;
  final VoidCallback onApprove;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 8, right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: AppIcon(icon, size: 22, color: context.tokens.boneMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleSmall),
                    ArrowText(summary, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            children: [
              TextButton(key: reviewKey, onPressed: onReview, child: Text(strings.sessionDmReview)),
              OfflineAware(
                builder: (context, canWrite) => FilledButton.tonal(
                  key: approveKey,
                  style: tonalButtonStyle(context),
                  onPressed: canWrite ? onApprove : null,
                  child: Text(strings.sessionDmApprove),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
