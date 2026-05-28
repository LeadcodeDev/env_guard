import 'dart:io';

import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

final class _ReusableEnv implements DefineEnvironment {
  static const String host = 'HOST';
  static const String port = 'PORT';

  @override
  final Map<String, EnvSchema> schema = {
    host: env.string(),
    port: env.number().integer(),
  };
}

void main() {
  tearDown(env.dispose);

  group('Regression', () {
    test('defineOf can be called multiple times with the same schema class', () {
      final dir = Directory.systemTemp.createTempSync();
      File('${dir.path}/.env').writeAsStringSync('HOST=localhost\nPORT=8080\n');

      final source = _ReusableEnv.new;
      env.defineOf(source, root: dir);
      expect(env.get(_ReusableEnv.host), 'localhost');
      expect(env.get(_ReusableEnv.port), 8080);

      env.dispose();
      env.defineOf(source, root: dir);
      expect(env.get(_ReusableEnv.host), 'localhost');
      expect(env.get(_ReusableEnv.port), 8080);

      dir.deleteSync(recursive: true);
    });

    test('values with = survive the full define() pipeline', () {
      final dir = Directory.systemTemp.createTempSync();
      File('${dir.path}/.env').writeAsStringSync('JWT=aa.bb=cc\n');

      env.define(root: dir, {'JWT': env.string()});

      expect(env.get('JWT'), 'aa.bb=cc');
      dir.deleteSync(recursive: true);
    });

    test('.env.example present alongside .env is ignored', () {
      final dir = Directory.systemTemp.createTempSync();
      File('${dir.path}/.env').writeAsStringSync('VAL=real\n');
      File('${dir.path}/.env.example').writeAsStringSync('VAL=template\n');

      env.define(root: dir, {'VAL': env.string()});

      expect(env.get('VAL'), 'real');
      dir.deleteSync(recursive: true);
    });
  });
}
