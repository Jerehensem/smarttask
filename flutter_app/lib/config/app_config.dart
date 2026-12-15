class AppConfig {
  AppConfig._();
  static const apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://hakiinventory.my.id/ukmc_api',
  );
}
