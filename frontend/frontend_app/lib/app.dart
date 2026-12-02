import 'package:flutter/material.dart';

import 'core/constants.dart';
import 'core/theme.dart';
import 'services/api_service.dart';
import 'services/storage.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/auth/login_page.dart';
import 'views/home_page.dart';

class ScannerApp extends StatefulWidget {
  const ScannerApp({super.key});

  @override
  State<ScannerApp> createState() => _ScannerAppState();
}

class _ScannerAppState extends State<ScannerApp> {
  late final ApiConfig _config = ApiConfig(baseUrl: defaultApiBase);
  late final ApiService _api = ApiService(config: _config, onUnauthorized: () => _auth.handleUnauthorized());
  late final AuthViewModel _auth = AuthViewModel(api: _api, config: _config, storage: AppStorage());

  @override
  void initState() {
    super.initState();
    _auth.init();
  }

  @override
  void dispose() {
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scanner VirusTotal',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        listenable: _auth,
        builder: (context, _) => switch (_auth.status) {
          AuthStatus.unknown => const Scaffold(body: Center(child: CircularProgressIndicator())),
          AuthStatus.signedOut => LoginPage(auth: _auth),
          AuthStatus.signedIn => HomePage(auth: _auth),
        },
      ),
    );
  }
}
