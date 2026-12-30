import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/core/network/exceptions/api_exception.dart';
import 'package:personal_ideal_web/core/network/models/api_response.dart';

void main() {
  group('ApiResponse.parseObject', () {
    test('parses success object envelope', () {
      final response = ApiResponse.parseObject(
        {
          'messageCode': 'data.success',
          'data': {'id': '1', 'name': 'Ada'},
        },
        fromJson: (json) => json,
      );

      expect(response.isSuccess, isTrue);
      expect(response.requireData()['name'], 'Ada');
    });

    test('throws on error envelope', () {
      expect(
        () => ApiResponse.parseObject(
          {
            'messageCode': 'error.identity.error',
            'data': null,
          },
          fromJson: (json) => json,
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            'error.identity.error',
          ),
        ),
      );
    });
  });

  group('ApiResponse.parseList', () {
    test('parses success list envelope', () {
      final response = ApiResponse.parseList(
        {
          'messageCode': 'data.success',
          'data': [
            {'id': '1'},
            {'id': '2'},
          ],
        },
        fromJson: (json) => json['id'] as String,
      );

      expect(response.requireData(), ['1', '2']);
    });

    test('throws when data is not a list', () {
      expect(
        () => ApiResponse.parseList(
          {
            'messageCode': 'data.success',
            'data': {'id': '1'},
          },
          fromJson: (json) => json,
        ),
        throwsA(isA<ApiException>()),
      );
    });
  });
}
