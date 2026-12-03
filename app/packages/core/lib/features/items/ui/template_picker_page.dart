import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import 'item_search_list.dart';

class TemplatePickerPage extends StatelessWidget {
  const TemplatePickerPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.itemPickerTitle)),
      body: ItemSearchList(
        campaignId: campaignId,
        showFilters: true,
        onSelected: (item) => Navigator.of(context).pop(item),
      ),
    );
  }
}
