import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../items/ui/quantity_dialog.dart';
import '../data/models.dart';
import '../data/session_controllers.dart';
import 'dm/add_stash_item_page.dart';
import 'session_feedback.dart';
import 'stash_dialogs.dart';

class StashActions {
  const StashActions({required this.campaign, required this.characters, this.takerCharacterId});

  final CampaignDetail campaign;
  final List<TableCharacter> characters;
  final String? takerCharacterId;

  StashController _controller(WidgetRef ref) =>
      ref.read(stashControllerProvider(campaign.id).notifier);

  Future<void> adjustMoney(BuildContext context, WidgetRef ref) async {
    final strings = context.l10n;
    final delta = await showDialog<int>(
      context: context,
      builder: (_) => StashMoneyDialog(system: ref.read(campaignSystemUiProvider(campaign.id))),
    );
    if (delta == null || !context.mounted) return;
    final currency = ref.read(campaignSystemUiProvider(campaign.id)).currencyTerm(context);
    await runTableAction(
      context,
      () => _controller(ref).adjustMoney(delta),
      success: delta > 0
          ? strings.sessionStashMoneyAdded(currency.noun, currency.capitalized)
          : strings.sessionStashMoneyWithdrawn(currency.noun, currency.capitalized),
    );
  }

  Future<void> splitMoney(BuildContext context, WidgetRef ref) async {
    final strings = context.l10n;
    final currency = ref.read(campaignSystemUiProvider(campaign.id)).currencyTerm(context);
    final chosen = await pickCharacters(
      context,
      title: strings.sessionStashSplitTitle(currency.noun, currency.capitalized),
      characters: characters,
      confirmLabel: strings.sessionStashSplit,
    );
    if (chosen == null || !context.mounted) return;
    final everyone = chosen.length == characters.length;
    await runTableAction(
      context,
      () => _controller(ref).splitMoney(characterIds: everyone ? null : chosen.toList()),
      success: strings.sessionStashMoneySplit(currency.noun, currency.capitalized),
    );
  }

  Future<void> setPlayersCanTake(BuildContext context, WidgetRef ref, bool value) async {
    final strings = context.l10n;
    await runTableAction(
      context,
      () async {
        await ref
            .read(campaignDetailControllerProvider(campaign.id).notifier)
            .updateSettings(playersCanTakeFromStash: value);
        ref.invalidate(stashControllerProvider(campaign.id));
      },
      success: value
          ? strings.sessionStashPlayersCanTake
          : strings.sessionStashDmOnly(ref.readGm(context, campaign.id)),
    );
  }

  Future<void> add(BuildContext context) => Navigator.of(
    context,
    rootNavigator: true,
  ).push<bool>(MaterialPageRoute(builder: (_) => AddStashItemPage(campaignId: campaign.id)));

  Future<void> take(BuildContext context, WidgetRef ref, StashItem item) async {
    final characterId = takerCharacterId;
    if (characterId == null) return;
    final strings = context.l10n;
    final quantity = await showQuantityDialog(
      context,
      title: strings.sessionStashTakeTitle,
      message: strings.sessionStashTakeMessage(item.item.name),
      max: item.quantity,
      initial: 1,
      confirmLabel: strings.sessionStashTake,
    );
    if (quantity == null || !context.mounted) return;
    await runTableAction(
      context,
      () => _controller(ref).take(item.id, characterId: characterId, quantity: quantity),
      success: strings.sessionStashTaken,
    );
  }

  Future<void> giveTo(BuildContext context, WidgetRef ref, StashItem item) async {
    final strings = context.l10n;
    final chosen = await pickCharacters(
      context,
      title: strings.sessionStashGiveTitle,
      characters: characters,
      confirmLabel: strings.sessionStashPick,
      single: true,
    );
    if (chosen == null || chosen.isEmpty || !context.mounted) return;
    final quantity = await showQuantityDialog(
      context,
      title: strings.sessionStashGiveTitle,
      message: strings.sessionStashGiveMessage(item.item.name),
      max: item.quantity,
      confirmLabel: strings.sessionStashGive,
    );
    if (quantity == null || !context.mounted) return;
    final name = characters.firstWhere((c) => c.id == chosen.first).name;
    await runTableAction(
      context,
      () => _controller(ref).take(item.id, characterId: chosen.first, quantity: quantity),
      success: strings.sessionStashGiven(name),
    );
  }

  Future<void> edit(BuildContext context, WidgetRef ref, StashItem item) async {
    final strings = context.l10n;
    final result = await showDialog<({int quantity, String notes})>(
      context: context,
      builder: (_) => EditStashItemDialog(item: item),
    );
    if (result == null || !context.mounted) return;
    await runTableAction(
      context,
      () => _controller(ref).updateItem(item.id, quantity: result.quantity, notes: result.notes),
      success: strings.sessionStashUpdated,
    );
  }

  Future<void> remove(BuildContext context, WidgetRef ref, StashItem item) async {
    final strings = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: strings.sessionStashRemoveTitle,
      message: strings.sessionStashRemoveMessage(item.item.name),
      confirmLabel: strings.sessionStashRemove,
    );
    if (!confirmed || !context.mounted) return;
    await runTableAction(
      context,
      () => _controller(ref).removeItem(item.id),
      success: strings.sessionStashRemoved,
    );
  }
}
