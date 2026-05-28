import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

void main() {
  tearDown(env.dispose);

  group('Missing value handling', () {
    test('optional missing key should be null in the validated result', () {
      final result = env.validate(
        {'OPT': env.string().optional()},
        <String, dynamic>{},
      );

      expect(result['OPT'], isNull);
    });

    test('get() should return null for a never-defined nullable type', () {
      final result = env.get<String?>('NEVER_DEFINED');
      expect(result, isNull);
    });

    test('get() should return the provided defaultValue when missing', () {
      final result = env.get<String>('NEVER_DEFINED', defaultValue: 'fallback');
      expect(result, 'fallback');
    });

    test('get() should not expose MissingValue to the caller', () {
      env.validate(
        {'OPT': env.string().optional()},
        <String, dynamic>{},
      );
      expect(env.get('OPT'), isNot(predicate((v) => v is MissingValue)));
    });
  });
}
