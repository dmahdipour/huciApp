enum AppLanguage { en, fr, fa }

extension AppLanguageExtension on AppLanguage {
  String get code => switch (this) {
    AppLanguage.en => 'en',
    AppLanguage.fr => 'fr',
    AppLanguage.fa => 'fa',
  };

  String get label => switch (this) {
    AppLanguage.en => 'EN',
    AppLanguage.fr => 'FR',
    AppLanguage.fa => 'FA',
  };

  String get displayName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.fr => 'Français',
    AppLanguage.fa => 'فارسی',
  };

  static AppLanguage fromCode(String code) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}
