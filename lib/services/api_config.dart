import 'package:flutter/foundation.dart';

/// Where the Plant Doctor backend (Node.js + MySQL) is running.
///
/// • Chrome / Windows / macOS / iOS simulator → http://localhost:3000
/// • Android emulator                         → http://10.0.2.2:3000 (automatic)
/// • Real phone on the same Wi‑Fi             → put your PC's IP below,
///   e.g. const String kPhoneHostOverride = '192.168.1.5';
const String kPhoneHostOverride = '';

class ApiConfig {
  static const int port = 3000;

  static String get baseUrl {
    if (kPhoneHostOverride.isNotEmpty) return 'http://$kPhoneHostOverride:$port';
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$port';
    }
    return 'http://localhost:$port';
  }

  static String get api => '$baseUrl/api';
}
