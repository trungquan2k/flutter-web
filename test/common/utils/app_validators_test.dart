import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/common/utils/app_validators.dart';

void main() {
  group('AppValidators.email', () {
    test('rejects empty', () {
      expect(AppValidators.email(null), isNotNull);
      expect(AppValidators.email(''), isNotNull);
      expect(AppValidators.email('   '), isNotNull);
    });

    test('rejects invalid shape', () {
      expect(AppValidators.email('not-an-email'), isNotNull);
      expect(AppValidators.email('a@b'), isNotNull);
    });

    test('accepts valid email', () {
      expect(AppValidators.email('admin@personalideal.dev'), isNull);
    });
  });

  group('AppValidators.password', () {
    test('enforces min length', () {
      expect(AppValidators.password('123'), isNotNull);
      expect(AppValidators.password('123456'), isNull);
    });
  });

  group('AppValidators.compose', () {
    test('returns first error', () {
      final validator = AppValidators.compose([
        AppValidators.email,
        (v) => AppValidators.minLength(v, 3, field: 'Email'),
      ]);
      expect(validator(''), contains('required'));
      expect(validator('bad'), contains('valid email'));
      expect(validator('ok@x.com'), isNull);
    });
  });
}
