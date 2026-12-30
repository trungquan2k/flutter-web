import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/common/utils/app_formatters.dart';
import 'package:personal_ideal_web/common/utils/result.dart';

void main() {
  group('AppFormatters', () {
    test('maskToken', () {
      expect(AppFormatters.maskToken(null), '—');
      expect(AppFormatters.maskToken('short'), 'short');
      expect(AppFormatters.maskToken('abcdefghijklmnop'), 'abcdefgh…');
    });

    test('joinNonEmpty', () {
      expect(
        AppFormatters.joinNonEmpty(['Sign in', 'DEV', null, '']),
        'Sign in · DEV',
      );
    });
  });

  group('Result', () {
    test('success path', () {
      const result = Success<int>(42);
      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, 42);
      expect(
        result.when(success: (v) => v * 2, failure: (_, __) => -1),
        84,
      );
    });

    test('failure path', () {
      final result = Failure<int>(Exception('boom'));
      expect(result.isFailure, isTrue);
      expect(result.valueOrNull, isNull);
      expect(
        result.when(success: (_) => 0, failure: (e, _) => e.toString()),
        contains('boom'),
      );
    });
  });
}
