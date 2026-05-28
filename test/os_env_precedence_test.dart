import 'dart:io';

import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

void main() {
  tearDown(env.dispose);

  group('OS env precedence', () {
    test('should not throw when a schema key already exists in OS env', () {
      final osKey = Platform.environment.keys.firstWhere(
        (k) => k == 'PATH' || k == 'HOME' || k == 'USER',
        orElse: () => Platform.environment.keys.first,
      );

      final dir = Directory.systemTemp.createTempSync();
      File('${dir.path}/.env').writeAsStringSync('$osKey=value_from_dotenv\n');

      expect(
        () => env.define(root: dir, {osKey: env.string()}),
        returnsNormally,
      );

      dir.deleteSync(recursive: true);
    });

    test('should let OS env override .env file values', () {
      final osKey = Platform.environment.keys.firstWhere(
        (k) => k == 'PATH' || k == 'HOME' || k == 'USER',
        orElse: () => Platform.environment.keys.first,
      );
      final osValue = Platform.environment[osKey]!;

      final dir = Directory.systemTemp.createTempSync();
      File('${dir.path}/.env').writeAsStringSync('$osKey=value_from_dotenv\n');

      env.define(root: dir, {osKey: env.string()});

      expect(env.get(osKey), osValue);

      dir.deleteSync(recursive: true);
    });

    test('should fall back to .env value when key is not in OS env', () {
      final dir = Directory.systemTemp.createTempSync();
      File('${dir.path}/.env').writeAsStringSync('CUSTOM_KEY=from_dotenv\n');

      env.define(root: dir, {'CUSTOM_KEY': env.string()});

      expect(env.get('CUSTOM_KEY'), 'from_dotenv');

      dir.deleteSync(recursive: true);
    });
  });
}
