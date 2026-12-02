import 'package:flutter/foundation.dart';

/// Pode ser sobrescrito no build: flutter run --dart-define=API_BASE=http://192.168.0.10:5000/api
const _apiBaseOverride = String.fromEnvironment('API_BASE');

const pollInterval = Duration(seconds: 6);
const pollMaxAttempts = 30;

/// Endereço padrão do backend conforme a plataforma:
/// - web: 127.0.0.1:5000 (o 'localhost' do Windows pode tentar IPv6 e travar)
/// - emulador Android: 10.0.2.2 (é como o emulador enxerga o PC)
/// - demais (iOS simulador, desktop): 127.0.0.1
/// No celular de verdade, troque pelo IP do PC no botão "Servidor" da tela de login.
String get defaultApiBase {
  if (_apiBaseOverride.isNotEmpty) return _apiBaseOverride;
  if (kIsWeb) return 'http://127.0.0.1:5000/api';
  if (defaultTargetPlatform == TargetPlatform.android) return 'http://10.0.2.2:5000/api';
  return 'http://127.0.0.1:5000/api';
}
