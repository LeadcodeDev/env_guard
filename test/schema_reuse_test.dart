import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

void main() {
  tearDown(env.dispose);

  group('Schema reuse', () {
    test('should keep coercion behavior when validate() is called twice', () {
      final schema = {'PORT': env.number().integer()};

      final first = env.validate(schema, {'PORT': '8080'});
      expect(first['PORT'], 8080);
      expect(first['PORT'], isA<int>());

      final second = env.validate(schema, {'PORT': '9090'});
      expect(second['PORT'], 9090);
      expect(second['PORT'], isA<int>());
    });

    test('should still report errors on subsequent validate() calls', () {
      final schema = {'PORT': env.number().integer()};

      env.validate(schema, {'PORT': '8080'});

      expect(
        () => env.validate(schema, {'PORT': 'not a number'}),
        throwsA(isA<Exception>()),
      );
    });

    test('should keep optional behavior across reuse', () {
      final schema = {'OPT': env.string().optional()};

      final first = env.validate(schema, <String, dynamic>{});
      expect(first['OPT'], isNot(isA<String>())); // missing, not coerced

      final second = env.validate(schema, {'OPT': 'hello'});
      expect(second['OPT'], 'hello');
    });
  });
}
