import 'package:flutter/foundation.dart';

class Env {
  static const String _override = String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://m3pjv394-4000.asse.devtunnels.ms/';
    }

    return 'http://m3pjv394-4000.asse.devtunnels.ms';
  }
}