/// Supported application languages across the entire RoomP app.
enum AppLanguage {
  hindi('hi', 'हिन्दी', 'हि'),
  english('en', 'English', 'EN'),
  tamil('ta', 'தமிழ்', 'த');

  final String code;
  final String nativeName;
  final String shortCode;

  const AppLanguage(this.code, this.nativeName, this.shortCode);

  static AppLanguage fromCode(String? code) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => AppLanguage.hindi,
    );
  }
}
