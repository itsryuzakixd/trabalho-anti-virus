import 'dart:typed_data';

import 'package:flutter/foundation.dart';

import '../core/constants.dart';
import '../models/download_file.dart';
import '../models/scan_result.dart';
import '../services/api_service.dart';

/// Estado e regras de apresentação da tela inicial. Não conhece widgets.
class HomeViewModel extends ChangeNotifier {
  HomeViewModel(this._api);

  final ApiService _api;
  bool _disposed = false;

  List<DownloadFile> _downloads = [];
  final Map<String, ScanResult> _results = {};
  bool _loading = false;
  String? _listError;
  int _minutes = 60;

  List<DownloadFile> get downloads => List.unmodifiable(_downloads);
  bool get loading => _loading;
  String? get listError => _listError;
  int get minutes => _minutes;

  ScanResult? resultFor(String name) => _results[name];

  /// Resultados de upload manual que não estão na lista de downloads.
  List<String> get uploadedNames {
    final names = _downloads.map((d) => d.name).toSet();
    return _results.keys.where((k) => !names.contains(k)).toList();
  }

  Future<void> loadDownloads() async {
    _loading = true;
    _listError = null;
    _notify();
    try {
      _downloads = await _api.fetchDownloads(_minutes);
    } catch (e) {
      _listError = 'Não consegui falar com o backend: $e';
    } finally {
      _loading = false;
      _notify();
    }
  }

  void setMinutes(int value) {
    _minutes = value;
    loadDownloads();
  }

  Future<void> scanDownload(String name) async {
    _setResult(name, const ScanResult.scanning());
    try {
      await _handleScan(name, await _api.scanDownload(name));
    } catch (e) {
      _setResult(name, ScanResult.failure('$e'));
    }
  }

  Future<void> scanUpload(String name, Uint8List bytes) async {
    _setResult(name, const ScanResult.scanning());
    try {
      await _handleScan(name, await _api.scanUpload(name, bytes));
    } catch (e) {
      _setResult(name, ScanResult.failure('$e'));
    }
  }

  Future<void> _handleScan(String name, ScanResult result) async {
    _setResult(name, result);
    if (result.status == ScanStatus.queued && result.analysisId != null) {
      await _pollAnalysis(name, result.analysisId!);
    }
  }

  Future<void> _pollAnalysis(String name, String id) async {
    for (var i = 0; i < pollMaxAttempts; i++) {
      await Future.delayed(pollInterval);
      if (_disposed) return;
      try {
        final r = await _api.fetchAnalysis(id);
        if (r.status == ScanStatus.done) {
          _setResult(name, r);
          return;
        }
      } catch (_) {}
    }
    _setResult(name, const ScanResult.failure('Tempo esgotado aguardando a análise.'));
  }

  void _setResult(String name, ScanResult result) {
    _results[name] = result;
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
