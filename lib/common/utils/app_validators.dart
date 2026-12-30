import 'package:personal_ideal_web/common/utils/extensions/string_extensions.dart';

/// Pure validators — unit-test without Flutter binding.
abstract final class AppValidators {
  static String? required(String? value, {String field = 'This field'}) {
    if (value.isNullOrBlank) return '$field is required';
    return null;
  }

  static String? email(String? value) {
    final requiredError = required(value, field: 'Email');
    if (requiredError != null) return requiredError;
    if (!value!.looksLikeEmail) return 'Enter a valid email';
    return null;
  }

  static String? password(
    String? value, {
    int minLength = 6,
  }) {
    final requiredError = required(value, field: 'Password');
    if (requiredError != null) return requiredError;
    if (value!.trim().length < minLength) {
      return 'Password must be at least $minLength characters';
    }
    return null;
  }

  static String? minLength(String? value, int min, {String field = 'Value'}) {
    final requiredError = required(value, field: field);
    if (requiredError != null) return requiredError;
    if (value!.trim().length < min) {
      return '$field must be at least $min characters';
    }
    return null;
  }

  /// Compose multiple validators; returns first error.
  static String? Function(String?) compose(
    List<String? Function(String?)> validators,
  ) {
    return (value) {
      for (final validator in validators) {
        final error = validator(value);
        if (error != null) return error;
      }
      return null;
    };
  }
}
