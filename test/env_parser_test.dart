import 'package:env_guard/env_guard.dart';
import 'package:test/test.dart';

void main() {
  tearDown(env.dispose);

  group('EnvParser', () {
    test('should preserve "=" characters inside the value', () {
      final values = env.parse('JWT_SECRET=abc=def=ghi');
      expect(values, {'JWT_SECRET': 'abc=def=ghi'});
    });

    test('should preserve ":" characters inside the value', () {
      final values = env.parse(
        'DATABASE_URL=postgres://user:pwd@host:5432/db',
      );
      expect(values, {'DATABASE_URL': 'postgres://user:pwd@host:5432/db'});
    });

    test('should support empty values', () {
      final values = env.parse('EMPTY=');
      expect(values, {'EMPTY': ''});
    });

    test('should trim whitespace around the value', () {
      final values = env.parse('PORT=   8080   ');
      expect(values, {'PORT': '8080'});
    });

    test('should strip surrounding double quotes', () {
      final values = env.parse('GREETING="hello world"');
      expect(values, {'GREETING': 'hello world'});
    });

    test('should strip surrounding single quotes', () {
      final values = env.parse("GREETING='hello world'");
      expect(values, {'GREETING': 'hello world'});
    });

    test('should strip inline comments after unquoted values', () {
      final values = env.parse('KEY=value # trailing comment');
      expect(values, {'KEY': 'value'});
    });

    test('should keep "#" when inside a quoted value', () {
      final values = env.parse('COLOR="#ff0000"');
      expect(values, {'COLOR': '#ff0000'});
    });

    test('should ignore lines without a key/value separator', () {
      final values = env.parse('NO_SEPARATOR_HERE\nVALID=ok');
      expect(values, {'VALID': 'ok'});
    });

    test('should skip blank lines and comment-only lines', () {
      final values = env.parse('\n# comment\n\nA=1');
      expect(values, {'A': '1'});
    });
  });
}
