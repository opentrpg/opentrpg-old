import '../data/models.dart';

enum ComposerMode { inventory, shop }

class ComposedItem {
  const ComposedItem({
    this.templateId,
    required this.overrides,
    this.quantity = 1,
    this.priceCp = 0,
    this.stock,
  });

  final String? templateId;
  final ItemOverrides overrides;
  final int quantity;
  final int priceCp;

  final int? stock;
}
