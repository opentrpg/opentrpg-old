import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/change_detail.dart';
import '../../../core/characters/models.dart';
import '../../../core/systems/system_registry.dart';
import '../../../l10n/core_l10n.dart';
import 'change_detail_parts.dart';

class ChangeDetailView extends ConsumerWidget {
  const ChangeDetailView({super.key, required this.request});

  final ChangeRequest request;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = context.l10n;
    final system = ref.watch(campaignSystemUiProvider(request.campaignId));
    final formatMoney = system.formatMoney;
    final detail =
        system.describeChangeRequest(request) ??
        describeCoreChange(request) ??
        PlainChangeDetail(genericPayloadLines(request.payload));
    return switch (detail) {
      SheetChangeDetail(:final fields) when fields.isEmpty => Text(strings.changeRequestsNoDetails),
      SheetChangeDetail(:final fields) => ChangeFieldTable(fields: fields),
      ItemChangeDetail() => ChangeItemDetailCard(detail: detail),
      RemoveItemDetail() => changeDetailLines(theme, [
        (label: strings.changeRequestsItem, value: detail.name),
        (label: strings.changeRequestsQuantityToRemove, value: '${detail.quantity}'),
        if (detail.had != null)
          (
            label: strings.changeRequestsHad,
            value: strings.changeRequestsHadLeft(detail.had!, detail.left! < 0 ? 0 : detail.left!),
          ),
      ]),
      MoneyChangeDetail() => changeDetailLines(theme, [
        if (detail.beforeCp != null)
          (label: strings.changeRequestsHad, value: formatMoney(detail.beforeCp!)),
        (
          label: detail.deltaCp >= 0 ? strings.changeRequestsReceives : strings.changeRequestsGives,
          value: formatMoney(detail.deltaCp.abs()),
        ),
        if (detail.afterCp != null)
          (label: strings.changeRequestsWillHave, value: formatMoney(detail.afterCp!)),
        if (detail.reason != null) (label: strings.changeRequestsReason, value: detail.reason!),
      ]),
      PlainChangeDetail(:final lines) when lines.isEmpty => Text(
        request.type == ChangeRequestType.activate
            ? strings.changeRequestsActivateDetail
            : strings.changeRequestsNoDetails,
      ),
      PlainChangeDetail(:final lines) => changeDetailLines(theme, lines),
      _ => Text(strings.changeRequestsNoDetails),
    };
  }
}
