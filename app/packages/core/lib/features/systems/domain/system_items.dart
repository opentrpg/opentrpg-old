class SystemItemOption {
  const SystemItemOption({required this.key, required this.label});

  factory SystemItemOption.fromJson(Map<String, dynamic> json) => SystemItemOption(
    key: json['key'] as String,
    label: json['label'] as String? ?? json['key'] as String,
  );

  final String key;
  final String label;
}

class SystemItemFilter {
  const SystemItemFilter({required this.key, required this.label, this.values = const []});

  factory SystemItemFilter.fromJson(Map<String, dynamic> json) => SystemItemFilter(
    key: json['key'] as String,
    label: json['label'] as String? ?? json['key'] as String,
    values: _options(json['values']),
  );

  final String key;
  final String label;
  final List<SystemItemOption> values;

  bool get isToggle => values.length == 1;
}

class SystemItems {
  const SystemItems({this.categories = const [], this.filters = const []});

  factory SystemItems.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return const SystemItems();
    final filters = json['filters'];
    return SystemItems(
      categories: _options(json['categories']),
      filters: [
        if (filters is List)
          for (final filter in filters.whereType<Map<String, dynamic>>())
            SystemItemFilter.fromJson(filter),
      ],
    );
  }

  final List<SystemItemOption> categories;
  final List<SystemItemFilter> filters;

  Iterable<SystemItemFilter> get toggles => filters.where((f) => f.isToggle);

  Iterable<SystemItemFilter> get choices => filters.where((f) => !f.isToggle);
}

List<SystemItemOption> _options(Object? json) => [
  if (json is List)
    for (final option in json.whereType<Map<String, dynamic>>()) SystemItemOption.fromJson(option),
];
