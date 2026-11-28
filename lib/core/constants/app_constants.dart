class AppConstants {
  AppConstants._();

  static const String appName = 'Nukkad Mart';
  static const String tagline = 'Discover local shops & products';
  static const String currencySymbol = '₹'; // Indian Rupee sign

  /// Placeholder shown in the header until location selection is built.
  static const String defaultLocation = 'Jaipur';
}

/// Build-time configuration. Values come from `--dart-define` so no
/// environment-specific value is hard-coded in source.
class AppConfig {
  AppConfig._();

  /// Backend base URL. Override per environment with
  /// `--dart-define=API_BASE_URL=...`.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://nukkadbackend.bhoomitechzone.shop/api',
  );
}
