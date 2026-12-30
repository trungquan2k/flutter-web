extension StringX on String {
  String get trimmed => trim();

  bool get isBlank => trim().isEmpty;

  bool get isNotBlank => !isBlank;

  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// Very light email shape check — prefer [AppValidators.email] in forms.
  bool get looksLikeEmail {
    final value = trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value);
  }
}

extension NullableStringX on String? {
  bool get isNullOrBlank => this == null || this!.trim().isEmpty;

  String orEmpty() => this ?? '';
}
