import 'dart:io';

import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

void main() {
  group('Loader', () {
    late Directory dir;

    setUp(() {
      dir = Directory.systemTemp.createTempSync();
    });

    tearDown(() {
      dir.deleteSync(recursive: true);
    });

    test('should match .env and .env.<environment> exactly', () {
      File('${dir.path}/.env').writeAsStringSync('A=1');
      File('${dir.path}/.env.production').writeAsStringSync('B=2');

      final names = Loader(dir).load().map((e) => e.name).toSet();
      expect(names, {'.env', '.env.production'});
    });

    test('should not match .env.example or .envbackup', () {
      File('${dir.path}/.env').writeAsStringSync('A=1');
      File('${dir.path}/.env.example').writeAsStringSync('B=2');
      File('${dir.path}/.envbackup').writeAsStringSync('C=3');

      final names = Loader(dir).load().map((e) => e.name).toSet();
      expect(names, {'.env'});
    });

    test('should not match files that merely contain ".env"', () {
      File('${dir.path}/notes.environment.md').writeAsStringSync('doc');
      File('${dir.path}/myenv.txt').writeAsStringSync('doc');
      File('${dir.path}/.env').writeAsStringSync('A=1');

      final names = Loader(dir).load().map((e) => e.name).toSet();
      expect(names, {'.env'});
    });
  });
}
