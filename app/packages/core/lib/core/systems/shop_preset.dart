import 'package:flutter/foundation.dart';

@immutable
class ShopCatalogFilter {
  const ShopCatalogFilter({required this.id, required this.label, this.category, this.subcategory});

  final String id;
  final String label;
  final String? category;
  final String? subcategory;
}

@immutable
class ShopPreset {
  const ShopPreset({required this.id, required this.label, required this.items});

  final String id;
  final String label;
  final Map<String, int?> items;
}
