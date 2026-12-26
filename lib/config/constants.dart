class AppConstants {
  AppConstants._();

  static const String appName = 'SafeYatra AI';
  static const String appTagline = 'Smart Tourist Safety & Incident Response';

  // Neon PostgreSQL (TCP/TLS)
  static const String neonConnectionString =
      String.fromEnvironment('NEON_CONNECTION_STRING', defaultValue: '');

  // OpenRouter AI Assistant
  static const String openRouterApiKey =
      String.fromEnvironment('OPENROUTER_API_KEY', defaultValue: '');
  static const String openRouterModel = String.fromEnvironment(
    'OPENROUTER_MODEL',
    defaultValue: 'nvidia/nemotron-3.5-super-vl:free',
  );

  // Python FastAPI ML Risk Engine (e.g. http://10.0.2.2:8000 or http://localhost:8000)
  static const String mlApiUrl =
      String.fromEnvironment('ML_API_URL', defaultValue: '');

  // Object Storage (optional)
  static const String storageUploadUrl =
      String.fromEnvironment('STORAGE_UPLOAD_URL', defaultValue: '');
  static const String storageApiKey =
      String.fromEnvironment('STORAGE_API_KEY', defaultValue: '');

  // Default Map Center (Nashik / Sahyadri Tourist Corridor)
  static const double defaultMapLat = 19.9974;
  static const double defaultMapLng = 73.7898;
  static const double defaultMapZoom = 14.2;

  // Layout & Animation
  static const double borderRadiusSmall = 12.0;
  static const double borderRadiusMedium = 16.0;
  static const double borderRadiusLarge = 20.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double minTouchTarget = 44.0;

  static const double fontSizeSmall = 12.0;
  static const double fontSizeMedium = 14.0;
  static const double fontSizeBody = 16.0;
  static const double fontSizeLarge = 20.0;
  static const double fontSizeXLarge = 24.0;
  static const double fontSizeXXLarge = 28.0;

  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationStandard = Duration(milliseconds: 300);
  static const Duration splashDelay = Duration(milliseconds: 1100);
}
