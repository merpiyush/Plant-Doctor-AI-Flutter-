import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';

/// AuthService — talks to the MySQL-backed API.
/// Accounts live in the database, so they survive app re-runs, reinstalls and
/// browser port changes. Only the login token + a display cache are kept locally.
class AuthService {
  static const _keyName = 'cached_user_name';
  static const _keyEmail = 'cached_user_email';
  static const _keyLastEmail = 'last_registered_email';

  static Future<void> _cacheUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, (user['name'] as String?) ?? '');
    await prefs.setString(_keyEmail, (user['email'] as String?) ?? '');
    await prefs.setString(_keyLastEmail, (user['email'] as String?) ?? '');
  }

  // ─── Register ─────────────────────────────────────────────────────────────
  /// Returns `null` on success, or an error message.
  static Future<String?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final data = await ApiClient.post('/auth/register', {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLastEmail, (data['email'] as String?) ?? email.trim().toLowerCase());
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ─── Login ─────────────────────────────────────────────────────────────────
  /// Returns `null` on success, or an error message.
  static Future<String?> login({
    required String email,
    required String password,
  }) async {
    try {
      final data = await ApiClient.post('/auth/login', {
        'email': email.trim(),
        'password': password,
      });
      await ApiClient.saveToken(data['token'] as String);
      await _cacheUser(data['user'] as Map<String, dynamic>);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ─── Logout ────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    await ApiClient.clearToken();
  }

  // ─── Session ───────────────────────────────────────────────────────────────
  /// True when a valid login token exists. If the server says the token is no
  /// longer valid we log out; if the server is simply unreachable we keep the
  /// session so the user isn't kicked out while offline.
  static Future<bool> isLoggedIn() async {
    if (await ApiClient.getToken() == null) return false;
    try {
      final data = await ApiClient.get('/auth/me');
      await _cacheUser(data['user'] as Map<String, dynamic>);
      return true;
    } on ApiException catch (e) {
      return e.statusCode == null; // network problem → stay logged in
    }
  }

  static Future<String> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyEmail) ?? '';
  }

  static Future<String> getName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyName) ?? '';
  }

  /// Email to pre-fill on the login screen.
  static Future<String> getRegisteredEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastEmail) ?? prefs.getString(_keyEmail) ?? '';
  }

  // ─── Update profile ────────────────────────────────────────────────────────
  /// Returns `null` on success, or an error message.
  static Future<String?> updateProfile({
    required String name,
    required String email,
  }) async {
    try {
      final data = await ApiClient.put('/auth/profile', {'name': name.trim(), 'email': email.trim()});
      await _cacheUser(data['user'] as Map<String, dynamic>);
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ─── Change password ───────────────────────────────────────────────────────
  static Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await ApiClient.put('/auth/password', {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  // ─── Forgot password (OTP) ─────────────────────────────────────────────────
  static Future<String?> sendResetCode(String email) async {
    try {
      await ApiClient.post('/auth/forgot-password', {'email': email.trim()});
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  static Future<String?> verifyResetCode(String email, String otp) async {
    try {
      await ApiClient.post('/auth/verify-otp', {'email': email.trim(), 'otp': otp});
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }

  static Future<String?> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      await ApiClient.post('/auth/reset-password', {
        'email': email.trim(),
        'otp': otp,
        'newPassword': newPassword,
      });
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
