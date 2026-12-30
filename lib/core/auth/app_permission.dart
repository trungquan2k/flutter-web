/// App-level permission codes (align with backend claims when available).
enum AppPermission {
  homeView('home.view'),
  settingsView('settings.view'),
  adminAccess('admin.access'),
  chatView('chat.view');

  const AppPermission(this.code);

  final String code;

  static AppPermission? tryParse(String? code) {
    if (code == null || code.isEmpty) return null;
    for (final permission in AppPermission.values) {
      if (permission.code == code) return permission;
    }
    return null;
  }

  static Set<String> codesOf(Iterable<AppPermission> permissions) {
    return permissions.map((p) => p.code).toSet();
  }
}
