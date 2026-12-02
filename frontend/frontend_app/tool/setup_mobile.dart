// Gera as pastas android/ e ios/ (que não existiam neste projeto, só web) e aplica os
// ajustes que o app precisa no celular: permissão de internet e HTTP local (sem HTTPS).
//
// Uso (dentro de frontend/frontend_app):   dart tool/setup_mobile.dart
import 'dart:io';

Future<void> main() async {
  if (!File('pubspec.yaml').existsSync()) {
    stderr.writeln('Rode este script dentro da pasta frontend/frontend_app.');
    exit(1);
  }

  stdout.writeln('1/4  Gerando android/ e ios/ (flutter create) ...');
  final create = await Process.start(
    'flutter',
    ['create', '--platforms=android,ios,web', '--project-name', 'frontend_app', '--org', 'com.example', '.'],
    mode: ProcessStartMode.inheritStdio,
    runInShell: true,
  );
  if (await create.exitCode != 0) {
    stderr.writeln('flutter create falhou. O Flutter está instalado e no PATH? (flutter doctor)');
    exit(1);
  }

  stdout.writeln('2/4  Ajustando permissões ...');
  _patchAndroid();
  _patchIos();

  stdout.writeln('3/4  Aplicando o ícone do app (opcional) ...');
  final add = await Process.run('flutter', ['pub', 'add', '--dev', 'flutter_launcher_icons'], runInShell: true);
  if (add.exitCode == 0) {
    final icons = await Process.run('dart', ['run', 'flutter_launcher_icons'], runInShell: true);
    stdout.writeln(icons.exitCode == 0
        ? '  Ícone aplicado.'
        : '  ! Não consegui aplicar o ícone (o app funciona do mesmo jeito).');
  } else {
    stdout.writeln('  ! Pulei o ícone (sem acesso ao pub.dev?).');
  }

  stdout.writeln('4/4  Baixando dependências (flutter pub get) ...');
  final pub = await Process.start('flutter', ['pub', 'get'], mode: ProcessStartMode.inheritStdio, runInShell: true);
  exit(await pub.exitCode);
}

void _patchAndroid() {
  final f = File('android/app/src/main/AndroidManifest.xml');
  if (!f.existsSync()) {
    stderr.writeln('  ! AndroidManifest.xml não encontrado, pulando.');
    return;
  }
  var s = f.readAsStringSync();
  if (!s.contains('android.permission.INTERNET')) {
    s = s.replaceFirst('<application', '<uses-permission android:name="android.permission.INTERNET"/>\n    <application');
  }
  if (!s.contains('usesCleartextTraffic')) {
    s = s.replaceFirst('<application', '<application\n        android:usesCleartextTraffic="true"');
  }
  f.writeAsStringSync(s);
  stdout.writeln('  Android: INTERNET + HTTP liberados.');
}

void _patchIos() {
  final f = File('ios/Runner/Info.plist');
  if (!f.existsSync()) {
    stderr.writeln('  ! Info.plist não encontrado, pulando.');
    return;
  }
  var s = f.readAsStringSync();
  if (!s.contains('NSAppTransportSecurity')) {
    const block = '''	<key>NSAppTransportSecurity</key>
	<dict>
		<key>NSAllowsArbitraryLoads</key>
		<true/>
	</dict>
	<key>NSLocalNetworkUsageDescription</key>
	<string>O app se conecta ao servidor de análise na sua rede local.</string>
''';
    final i = s.lastIndexOf('</dict>');
    if (i != -1) s = s.substring(0, i) + block + s.substring(i);
  }
  f.writeAsStringSync(s);
  stdout.writeln('  iOS: acesso HTTP/rede local liberado.');
}
