import 'dart:io';

typedef EnvEntry = ({String name, String content});

final class Loader {
  static final RegExp _envFilePattern = RegExp(r'^\.env(\.[\w-]+)?$');
  static const _templateSuffixes = {'example', 'sample', 'template', 'dist'};

  final Directory root;

  Loader(this.root);

  List<EnvEntry> load() {
    final List<EnvEntry> values = [];
    final elements = root.listSync();

    final environments = elements
        .whereType<File>()
        .where((element) {
          final name = element.uri.pathSegments.last;
          if (!_envFilePattern.hasMatch(name)) return false;
          final suffix = name.substring('.env'.length);
          if (suffix.isEmpty) return true;
          return !_templateSuffixes.contains(suffix.substring(1));
        })
        .toList();

    for (final file in environments) {
      values.add((name: file.uri.pathSegments.last, content: file.readAsStringSync()));
    }

    return values;
  }
}
