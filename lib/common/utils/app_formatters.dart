/// Pure string/number format helpers (no Flutter deps).
abstract final class AppFormatters {
  static String maskToken(String? token, {int visible = 8}) {
    if (token == null || token.isEmpty) return '—';
    if (token.length <= visible) return token;
    return '${token.substring(0, visible)}…';
  }

  static String joinNonEmpty(List<String?> parts, {String separator = ' · '}) {
    return parts
        .whereType<String>()
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .join(separator);
  }
}
