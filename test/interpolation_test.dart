import 'dart:io';

import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

void main() {
  tearDown(env.dispose);

  Directory writeEnv(String content) {
    final dir = Directory.systemTemp.createTempSync();
    File('${dir.path}/.env').writeAsStringSync(content);
    return dir;
  }

  group('Interpolation', () {
    test('should resolve ${dollarVar()} syntax', () {
      final dir = writeEnv('HOST=localhost\nURL=\${HOST}:8080\n');
      env.define(root: dir, {'HOST': env.string(), 'URL': env.string()});

      expect(env.get('URL'), 'localhost:8080');
      dir.deleteSync(recursive: true);
    });

    test('should still resolve legacy {VAR} syntax', () {
      final dir = writeEnv('HOST=localhost\nURL={HOST}:8080\n');
      env.define(root: dir, {'HOST': env.string(), 'URL': env.string()});

      expect(env.get('URL'), 'localhost:8080');
      dir.deleteSync(recursive: true);
    });

    test('should detect direct circular references without stack overflow', () {
      final dir = writeEnv('A=\${B}\nB=\${A}\n');
      env.define(root: dir, {'A': env.string(), 'B': env.string()});

      expect(() => env.get('A'), throwsA(isA<EnvGuardException>()));
      dir.deleteSync(recursive: true);
    });

    test('should not interpret { in raw JSON values', () {
      final dir = writeEnv('CONFIG={"a":"b"}\n');
      env.define(root: dir, {'CONFIG': env.string()});

      expect(env.get('CONFIG'), '{"a":"b"}');
      dir.deleteSync(recursive: true);
    });
  });
}

String dollarVar() => r'${VAR}';
