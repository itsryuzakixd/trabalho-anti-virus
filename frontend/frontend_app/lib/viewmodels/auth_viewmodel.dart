import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/storage.dart';

enum AuthStatus { unknown, signedOut, signedIn }

/// Estado de login do app. Não conhece widgets.
class AuthViewModel extends ChangeNotifier {
  AuthViewModel({required this.api, required this.config, required AppStorage storage})
      : _storage = storage;

  final ApiService api;
  final ApiConfig config;
  final AppStorage _storage;

  AuthStatus _status = AuthStatus.unknown;
  AppUser? _user;
  bool _disposed = false;

  AuthStatus get status => _status;
  AppUser? get user => _user;
  String get baseUrl => config.baseUrl;

  /// Chamado na abertura do app: restaura o endereço do servidor e a sessão salva.
  Future<void> init() async {
    config.baseUrl = await _storage.readBaseUrl() ?? defaultApiBase;
    final token = await _storage.readToken();
    if (token == null) {
      _set(AuthStatus.signedOut);
      return;
    }
    config.token = token;
    try {
      _user = await api.me();
      _set(AuthStatus.signedIn);
    } on ApiException catch (e) {
      config.token = null;
      // 401 = sessão vencida: apaga o token salvo.
      // Outro erro (ex.: servidor desligado): vai para o login, mas mantém o token salvo.
      if (e.statusCode == 401) await _storage.clearToken();
      _set(AuthStatus.signedOut);
    }
  }

  Future<void> login(String email, String password) async =>
      _startSession(await api.login(email, password));

  Future<void> register(String name, String email, String password) async =>
      _startSession(await api.register(name, email, password));

  Future<String?> forgotPassword(String email) => api.forgotPassword(email);

  Future<String> resetPassword(String email, String code, String password) =>
      api.resetPassword(email, code, password);

  Future<void> logout() async {
    try {
      await api.logout();
    } catch (_) {
      // sem rede ou sessão já vencida: sai do mesmo jeito
    }
    await _endSession();
  }

  /// Chamado pelo ApiService quando o backend responde 401 numa rota protegida.
  void handleUnauthorized() {
    if (_status == AuthStatus.signedIn) _endSession();
  }

  /// Normaliza o que a pessoa digitou: "192.168.0.10:5000" -> "http://192.168.0.10:5000/api".
  static String normalizeBaseUrl(String input) {
    var url = input.trim();
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    if (url.isEmpty) return defaultApiBase;
    if (!url.startsWith('http://') && !url.startsWith('https://')) url = 'http://$url';
    if (!url.endsWith('/api')) url = '$url/api';
    return url;
  }

  Future<void> setBaseUrl(String input) async {
    final url = normalizeBaseUrl(input);
    config.baseUrl = url;
    await _storage.saveBaseUrl(url);
    _notify();
  }

  Future<void> resetBaseUrl() async {
    await _storage.clearBaseUrl();
    config.baseUrl = defaultApiBase;
    _notify();
  }

  Future<void> _startSession(AuthResponse r) async {
    config.token = r.token;
    _user = r.user;
    await _storage.saveToken(r.token);
    _set(AuthStatus.signedIn);
  }

  Future<void> _endSession() async {
    config.token = null;
    _user = null;
    await _storage.clearToken();
    _set(AuthStatus.signedOut);
  }

  void _set(AuthStatus s) {
    _status = s;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
