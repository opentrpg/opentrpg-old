class ContentOriginal {
  const ContentOriginal({required this.language, this.fields = const {}});

  static ContentOriginal? fromJson(Object? json) {
    if (json is! Map) return null;
    final language = json['language'];
    if (language is! String || language.isEmpty) return null;
    return ContentOriginal(
      language: language,
      fields: {
        for (final e in json.entries)
          if (e.key != 'language') '${e.key}': e.value,
      },
    );
  }

  final String language;
  final Map<String, Object?> fields;

  String? get name => text('name');

  String? text(String field) {
    final value = fields[field];
    return value is String && value.trim().isNotEmpty ? value : null;
  }

  List<String> paragraphs(String field) => switch (fields[field]) {
    final List<Object?> list => [
      for (final e in list)
        if (e != null) '$e',
    ],
    final String text when text.trim().isNotEmpty => [text],
    _ => const [],
  };
}

String? contentLanguageOf(Map<String, dynamic> json) {
  final language = json['language'];
  return language is String && language.isNotEmpty ? language : null;
}
