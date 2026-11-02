// Backend settings are injected at build time instead of being hardcoded.
// The original Firebase projects used by the course are no longer available,
// so these values are empty unless provided with --dart-define.
class BackendConfig {
  static const String firebaseWebApiKey =
      String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const String databaseHost =
      String.fromEnvironment('FIREBASE_DATABASE_HOST');
}
