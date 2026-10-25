/// User-selectable visual themes.
enum AppThemeId {
  rose,
  navy,
}

extension AppThemeIdX on AppThemeId {
  String get prefsValue => name;

  static AppThemeId fromPrefs(String? raw) {
    return AppThemeId.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => AppThemeId.navy,
    );
  }
}
