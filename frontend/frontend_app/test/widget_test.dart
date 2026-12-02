import 'package:flutter_test/flutter_test.dart';
import 'package:frontend_app/app.dart';
import 'package:frontend_app/core/validators.dart';
import 'package:frontend_app/models/scan_result.dart';
import 'package:frontend_app/viewmodels/auth_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('sem sessão salva, o app abre na tela de login', (tester) async {
    await tester.pumpWidget(const ScannerApp());
    await tester.pumpAndSettle();

    expect(find.text('Entrar'), findsOneWidget);
    expect(find.text('Esqueci minha senha'), findsOneWidget);
    expect(find.text('Não tem conta? Cadastre-se'), findsOneWidget);
  });

  test('validadores de formulário', () {
    expect(validateEmail('ana@exemplo.com'), isNull);
    expect(validateEmail('ana@'), isNotNull);
    expect(validatePassword('1234567'), isNotNull);
    expect(validatePassword('12345678'), isNull);
    expect(validateCode('123456'), isNull);
    expect(validateCode('12345'), isNotNull);
    expect(validateSame(() => 'abc')('abc'), isNull);
    expect(validateSame(() => 'abc')('abd'), isNotNull);
  });

  test('normalização do endereço do servidor', () {
    expect(AuthViewModel.normalizeBaseUrl('192.168.0.10:5000'), 'http://192.168.0.10:5000/api');
    expect(AuthViewModel.normalizeBaseUrl('http://10.0.2.2:5000/'), 'http://10.0.2.2:5000/api');
    expect(AuthViewModel.normalizeBaseUrl('https://meu.site/api'), 'https://meu.site/api');
  });

  test('ScanStats soma motores e identifica detecções', () {
    final s = ScanStats.fromJson({'malicious': 2, 'harmless': 60, 'suspicious': 1});
    expect(s.total, 63);
    expect(s.malicious, 2);
    expect(s.suspicious, 1);
  });
}
