import 'package:flutter/foundation.dart';

class AppConfig {
  static String get baseUrl {
    const configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (configuredBaseUrl.isNotEmpty) {
      return configuredBaseUrl;
    }

    if (kIsWeb) {
      return Uri.base.origin;
    }

    return 'http://127.0.0.1:8000';
  }
}
