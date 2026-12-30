import 'package:flutter_test/flutter_test.dart';
import 'package:personal_ideal_web/core/network/api_paths.dart';
import 'package:personal_ideal_web/core/network/http_status_action.dart';

void main() {
  group('ApiPaths.isPublicAuth', () {
    test('matches login/forgot/signup variants', () {
      expect(ApiPaths.isPublicAuth('/auth/login'), isTrue);
      expect(ApiPaths.isPublicAuth('/auth/signup'), isTrue);
      expect(ApiPaths.isPublicAuth('/auth/register'), isTrue);
      expect(ApiPaths.isPublicAuth('/auth/forgot-password?email=a'), isTrue);
      expect(ApiPaths.isPublicAuth('/auth/forgot'), isTrue);
      expect(ApiPaths.isPublicAuth('/auth/reset-password'), isTrue);
    });

    test('rejects protected paths', () {
      expect(ApiPaths.isPublicAuth('/auth/me'), isFalse);
      expect(ApiPaths.isPublicAuth('/users'), isFalse);
      expect(ApiPaths.isPublicAuth('/auth/logout'), isFalse);
    });
  });

  group('HttpStatusActionResolver', () {
    test('401 on login/forgot/signup does not logout', () {
      for (final path in ApiPaths.publicAuth) {
        expect(
          HttpStatusActionResolver.resolve(statusCode: 401, path: path),
          HttpStatusAction.none,
        );
      }
    });

    test('401 on protected API forces logout', () {
      expect(
        HttpStatusActionResolver.resolve(statusCode: 401, path: '/auth/me'),
        HttpStatusAction.forceLogout,
      );
      expect(
        HttpStatusActionResolver.resolve(statusCode: 401, path: '/orders'),
        HttpStatusAction.forceLogout,
      );
    });

    test('403 goes forbidden', () {
      expect(
        HttpStatusActionResolver.resolve(statusCode: 403, path: '/admin'),
        HttpStatusAction.goForbidden,
      );
    });

    test('404 goes not found', () {
      expect(
        HttpStatusActionResolver.resolve(statusCode: 404, path: '/missing'),
        HttpStatusAction.goNotFound,
      );
    });

    test('skip flag disables global handling', () {
      expect(
        HttpStatusActionResolver.resolve(
          statusCode: 401,
          path: '/auth/me',
          skipGlobalHandling: true,
        ),
        HttpStatusAction.none,
      );
    });
  });
}
