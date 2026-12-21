import 'dart:io';

import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

final class _OsValue implements Enumerable<String> {
  @override
  final String value;

  const _OsValue(this.value);
}

enum _Mode implements Enumerable<String> {
  development('development'),
  production('production');

  @override
  final String value;

  const _Mode(this.value);
}

String _osKey() => Platform.environment.keys.firstWhere(
  (k) => k == 'PATH' || k == 'HOME' || k == 'USER',
  orElse: () => Platform.environment.keys.first,
);

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync());
  tearDown(() {
    env.dispose();
    dir.deleteSync(recursive: true);
  });

  group('Multiple define calls', () {
    test('keep a value transformed from the OS environment', () {
      final osKey = _osKey();
      final source = [_OsValue(Platform.environment[osKey]!)];
      File('${dir.path}/.env').writeAsStringSync('OTHER=x\n');

      env.define(root: dir, {osKey: env.enumerable(source)});
      env.define(root: dir, {'OTHER': env.string()});

      expect(env.get<_OsValue>(osKey), same(source.first));
      expect(env.get<String>('OTHER'), 'x');
    });

    test('accept a key already validated by a previous define', () {
      final osKey = _osKey();
      final source = [_OsValue(Platform.environment[osKey]!)];

      env.define(root: dir, {osKey: env.enumerable(source)});
      env.define(root: dir, {osKey: env.enumerable(source)});

      expect(env.get<_OsValue>(osKey), same(source.first));
    });

    test('accept a .env key already validated by a previous define', () {
      File('${dir.path}/.env').writeAsStringSync('MODE=production\nPORT=80\n');
      final schema = {
        'MODE': env.enumerable(_Mode.values),
        'PORT': env.number().integer(),
      };

      env.define(root: dir, schema);
      env.define(root: dir, schema);

      expect(env.get<_Mode>('MODE'), _Mode.production);
      expect(env.get<int>('PORT'), 80);
    });

    test('fill a key left null by a define without the OS environment', () {
      final osKey = _osKey();

      env.define(root: dir, includeDartEnv: false, {
        osKey: env.string().optional(),
      });
      env.define(root: dir, {'UNRELATED': env.string().optional()});

      expect(env.get<String>(osKey), Platform.environment[osKey]);
    });

    test('load .env.<DART_ENV> when DART_ENV was validated as an enum', () {
      final current = Platform.environment['DART_ENV'] ?? 'development';
      final source = [_OsValue(current)];
      File('${dir.path}/.env').writeAsStringSync('TARGET=base\n');
      File('${dir.path}/.env.$current').writeAsStringSync('TARGET=$current\n');

      env.define(root: dir, {'DART_ENV': env.enumerable(source)});
      env.define(root: dir, {'TARGET': env.string()});

      expect(env.get<_OsValue>('DART_ENV'), same(source.first));
      expect(env.get<String>('TARGET'), current);
    });

    test('let the OS DART_ENV replace the default set without it', () {
      env.define(root: dir, includeDartEnv: false, {});
      env.define(root: dir, {});

      expect(
        env.get<String>('DART_ENV'),
        Platform.environment['DART_ENV'] ?? 'development',
      );
    });
  });
}
