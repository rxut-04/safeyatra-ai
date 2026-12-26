class ApiConstants {
  ApiConstants._();

  static const String geoapifyApiKey = String.fromEnvironment(
    'GEOAPIFY_API_KEY',
    defaultValue: '2a77397c72084c50ae930eabc964a893',
  );

  static const String geoapifyTileUrl =
      'https://maps.geoapify.com/v1/tile/osm-bright/{z}/{x}/{y}.png?apiKey={apiKey}';

  static const String geoapifyRoutingUrl =
      'https://api.geoapify.com/v1/routing';

  static const String geoapifyGeocodingUrl =
      'https://api.geoapify.com/v1/geocode/search';

  static const String geoapifyReverseUrl =
      'https://api.geoapify.com/v1/geocode/reverse';
}
