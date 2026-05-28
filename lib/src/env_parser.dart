import 'dart:convert';

final class EnvParser {
  Map<String, dynamic> parse(String content) {
    final Map<String, String> values = {};
    final lines = const LineSplitter().convert(content);

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) {
        continue;
      }

      var separatorIndex = trimmed.indexOf('=');
      if (separatorIndex == -1) {
        separatorIndex = trimmed.indexOf(':');
      }
      if (separatorIndex <= 0) {
        continue;
      }

      final key = trimmed.substring(0, separatorIndex).trim();
      final rawValue = trimmed.substring(separatorIndex + 1);
      values[key] = _normalizeValue(rawValue);
    }

    return values;
  }

  String _normalizeValue(String raw) {
    var value = raw.trim();
    if (value.isEmpty) return value;

    final first = value[0];
    if ((first == '"' || first == "'") && value.length >= 2 && value.endsWith(first)) {
      return value.substring(1, value.length - 1);
    }

    final commentIndex = value.indexOf('#');
    if (commentIndex == -1) return value;

    final beforeComment = value.substring(0, commentIndex);
    if (beforeComment.isEmpty || beforeComment.endsWith(' ') || beforeComment.endsWith('\t')) {
      return beforeComment.trimRight();
    }
    return value;
  }
}
