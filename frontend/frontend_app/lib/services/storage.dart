import 'package:shared_preferences/shared_preferences.dart';

/// Guarda token de login e endereço do servidor (funciona no web, Android e iOS).
class AppStorage {
  static const _tokenKey = 'auth_token';
  static const _baseKey = 'api_base';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<String?> readToken() async => (await _prefs).getString(_tokenKey);
  Future<void> saveToken(String token) async => (await _prefs).setString(_tokenKey, token);
  Future<void> clearToken() async => (await _prefs).remove(_tokenKey);

  Future<String?> readBaseUrl() async => (await _prefs).getString(_baseKey);
  Future<void> saveBaseUrl(String url) async => (await _prefs).setString(_baseKey, url);
  Future<void> clearBaseUrl() async => (await _prefs).remove(_baseKey);
}
