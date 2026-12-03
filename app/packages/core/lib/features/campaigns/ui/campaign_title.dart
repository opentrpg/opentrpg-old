import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/realtime/realtime_status_icon.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import '../domain/campaign_models.dart';

String campaignRoleTitle(CampaignRole role, String gm, [CoreLocalizations? l10n]) {
  final strings = l10n ?? lookupCoreLocalizations(deviceLocale());
  return role.isAtLeastDm ? strings.campaignShellRoleDm(gm) : strings.campaignShellRolePlayer;
}

class CampaignTitle extends StatelessWidget {
  const CampaignTitle({
    super.key,
    required this.name,
    required this.subtitle,
    required this.nameStyle,
    required this.subtitleStyle,
    this.status,
  });

  final String name;
  final String? subtitle;
  final TextStyle nameStyle;
  final TextStyle subtitleStyle;

  final Widget? status;

  static const _padding = 2.0;
  static const _statusGap = 6.0;

  static double heightFor(
    BuildContext context, {
    required String name,
    required String? subtitle,
    required TextStyle nameStyle,
    required TextStyle subtitleStyle,
    required double maxWidth,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, TextStyle style, int lines, double width) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: lines,
      )..layout(maxWidth: width < 1 ? 1 : width);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    const seal = RealtimeStatusIcon.inlineSize;
    final roleLine = subtitle == null
        ? seal
        : math.max(seal, measure(subtitle, subtitleStyle, 1, maxWidth - seal - _statusGap));
    final total = measure(name, nameStyle, 2, maxWidth) + roleLine + 2 * _padding;
    return total < kToolbarHeight ? kToolbarHeight : total.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          key: const Key('campaign-title'),
          style: nameStyle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        if (subtitle != null || status != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (subtitle != null)
                Flexible(
                  child: Text(
                    subtitle!,
                    key: const Key('campaign-role'),
                    style: subtitleStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (subtitle != null && status != null) const SizedBox(width: _statusGap),
              ?status,
            ],
          ),
      ],
    );
  }
}
