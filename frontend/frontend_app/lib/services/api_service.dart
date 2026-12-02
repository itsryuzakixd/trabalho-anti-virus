import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/download_file.dart';
import '../models/scan_result.dart';
import '../models/user.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Endereço do backend e token atual (compartilhado entre login e o resto do app).
class ApiConfig {
  String baseUrl;
  String? token;
  ApiConfig({required this.baseUrl, this.token});
}

/// Única camada que conversa com o backend Flask.
class ApiService {
  ApiService({required this.config, http.Client? client, this.onUnauthorized})
      : _client = client ?? http.Client();

  final ApiConfig config;
  final http.Client _client;
  final VoidCallback? onUnauthorized;

  static const _timeout = Duration(seconds: 20);
  static const _uploadTimeout = Duration(minutes: 5);

  Uri _uri(String path) => Uri.parse('${config.baseUrl}$path');

  Map<String, String> _headers({bool auth = false, bool json = false}) => {
        if (json) 'Content-Type': 'application/json',
        if (auth && config.token != null) 'Authorization': 'Bearer ${config.token}',
      };

  Future<dynamic> _send(Future<http.Response> Function() call, {bool auth = false}) async {
    try {
      return _decode(await call(), auth: auth);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw ApiException('O servidor demorou demais para responder (${config.baseUrl}).');
    } catch (_) {
      throw ApiException(
        'Não consegui conectar ao servidor (${config.baseUrl}). '
        'Confira se o backend está rodando e se o endereço está certo.',
      );
    }
  }

  dynamic _decode(http.Response r, {required bool auth}) {
    dynamic body;
    try {
      body = r.bodyBytes.isEmpty ? null : jsonDecode(utf8.decode(r.bodyBytes));
    } catch (_) {
      body = null;
    }
    if (r.statusCode >= 200 && r.statusCode < 300) return body;
    if (r.statusCode == 401 && auth) onUnauthorized?.call();
    final msg = body is Map && body['error'] != null ? '${body['error']}' : 'Erro ${r.statusCode}';
    throw ApiException(msg, r.statusCode);
  }

  // ---------------- autenticação ----------------

  Future<AuthResponse> register(String name, String email, String password) async {
    final body = await _send(() => _client
        .post(_uri('/auth/register'),
            headers: _headers(json: true),
            body: jsonEncode({'name': name.trim(), 'email': email.trim(), 'password': password}))
        .timeout(_timeout));
    return AuthResponse.fromJson(body as Map<String, dynamic>);
  }

  Future<AuthResponse> login(String email, String password) async {
    final body = await _send(() => _client
        .post(_uri('/auth/login'),
            headers: _headers(json: true),
            body: jsonEncode({'email': email.trim(), 'password': password}))
        .timeout(_timeout));
    return AuthResponse.fromJson(body as Map<String, dynamic>);
  }

  /// Devolve o código só quando o backend está em modo de teste (DEV_SHOW_RESET_CODE=true).
  Future<String?> forgotPassword(String email) async {
    final body = await _send(() => _client
        .post(_uri('/auth/forgot-password'),
            headers: _headers(json: true), body: jsonEncode({'email': email.trim()}))
        .timeout(_timeout));
    return (body as Map<String, dynamic>)['dev_code'] as String?;
  }

  Future<String> resetPassword(String email, String code, String password) async {
    final body = await _send(() => _client
        .post(_uri('/auth/reset-password'),
            headers: _headers(json: true),
            body: jsonEncode({'email': email.trim(), 'code': code.trim(), 'password': password}))
        .timeout(_timeout));
    return (body as Map<String, dynamic>)['message'] as String? ?? 'Senha alterada.';
  }

  Future<AppUser> me() async {
    final body = await _send(
      () => _client.get(_uri('/auth/me'), headers: _headers(auth: true)).timeout(_timeout),
      auth: true,
    );
    return AppUser.fromJson((body as Map<String, dynamic>)['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    await _send(
      () => _client.post(_uri('/auth/logout'), headers: _headers(auth: true)).timeout(_timeout),
    );
  }

  // ---------------- scanner ----------------

  Future<List<DownloadFile>> fetchDownloads(int minutes) async {
    final body = await _send(
      () => _client.get(_uri('/downloads?minutes=$minutes'), headers: _headers(auth: true)).timeout(_timeout),
      auth: true,
    );
    return (body as List).map((e) => DownloadFile.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ScanResult> scanDownload(String filename) async {
    final body = await _send(
      () => _client
          .post(_uri('/scan/download'),
              headers: _headers(auth: true, json: true), body: jsonEncode({'filename': filename}))
          .timeout(_uploadTimeout),
      auth: true,
    );
    return ScanResult.fromJson(body as Map<String, dynamic>);
  }

  Future<ScanResult> scanUpload(String filename, Uint8List bytes) async {
    final body = await _send(() async {
      final req = http.MultipartRequest('POST', _uri('/scan/upload'))
        ..headers.addAll(_headers(auth: true))
        ..files.add(http.MultipartFile.fromBytes('file', bytes, filename: filename));
      final streamed = await _client.send(req).timeout(_uploadTimeout);
      return http.Response.fromStream(streamed);
    }, auth: true);
    return ScanResult.fromJson(body as Map<String, dynamic>);
  }

  Future<ScanResult> fetchAnalysis(String id) async {
    final body = await _send(
      () => _client.get(_uri('/analysis/$id'), headers: _headers(auth: true)).timeout(_timeout),
      auth: true,
    );
    return ScanResult.fromJson(body as Map<String, dynamic>, submitted: true);
  }
}
