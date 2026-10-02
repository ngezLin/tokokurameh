/// App metadata constants.
///
/// The build date is injected at compile time via --dart-define=BUILD_DATE=ddMMyyyy.
/// If not provided, it falls back to a hardcoded date (update manually).
class AppInfo {
  AppInfo._();

  static const String version = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.1.0',
  );

  /// Injected by: flutter build apk --dart-define=BUILD_DATE=30092026
  /// Falls back to the hardcoded value if not provided.
  static const String _buildDate = String.fromEnvironment(
    'BUILD_DATE',
    defaultValue: '30092026',
  );

  /// Formatted as dd/MM/yyyy
  static String get lastUpdate {
    if (_buildDate.length == 8) {
      return '${_buildDate.substring(0, 2)}/${_buildDate.substring(2, 4)}/${_buildDate.substring(4)}';
    }
    return _buildDate;
  }

  static String get displayVersion => 'v$version';
  static String get fullVersionString => 'v$version • Last update: $lastUpdate';
}
