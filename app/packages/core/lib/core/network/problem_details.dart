import 'package:dio/dio.dart';

String? problemDetail(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is! Map) return null;
  final detail = data['detail'];
  return detail is String && detail.trim().isNotEmpty ? detail.trim() : null;
}

Map<String, List<String>> problemErrors(Object error) {
  if (error is! DioException) return const {};
  final data = error.response?.data;
  if (data is! Map) return const {};
  final errors = data['errors'];
  if (errors is! Map) return const {};
  return {
    for (final e in errors.entries)
      if (e.value case final List messages)
        '${e.key}': [
          for (final m in messages)
            if (m is String && m.trim().isNotEmpty) m.trim(),
        ]
      else if (e.value case final String message when message.trim().isNotEmpty)
        '${e.key}': [message.trim()],
  };
}

String? problemMessage(Object error) {
  final lines = <String>[];
  final detail = problemDetail(error);
  if (detail != null) lines.add(detail);
  for (final messages in problemErrors(error).values) {
    for (final m in messages) {
      if (!lines.contains(m)) lines.add(m);
    }
  }
  return lines.isEmpty ? null : lines.join('\n');
}

String? problemCode(Object error) {
  if (error is! DioException) return null;
  final data = error.response?.data;
  if (data is! Map) return null;
  final code = data['code'];
  return code is String && code.trim().isNotEmpty ? code.trim() : null;
}
