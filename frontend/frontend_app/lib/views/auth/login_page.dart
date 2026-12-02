import 'package:flutter/material.dart';

import '../../core/validators.dart';
import '../../services/api_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'auth_widgets.dart';
import 'forgot_password_page.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final AuthViewModel auth;
  const LoginPage({super.key, required this.auth});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.auth.login(_email.text, _password.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Bem-vindo de volta',
      subtitle: 'Entre para escanear seus arquivos',
      actions: [
        IconButton(
          tooltip: 'Servidor',
          icon: const Icon(Icons.settings_ethernet),
          onPressed: () => showServerDialog(context, widget.auth),
        ),
      ],
      children: [
        Form(
          key: _form,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _email,
                  label: 'E-mail',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  validator: validateEmail,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _password,
                  autofillHints: const [AutofillHints.password],
                  validator: (v) => validateRequired(v, message: 'Informe sua senha.'),
                  onSubmitted: _submit,
                ),
              ],
            ),
          ),
        ),
        if (_error != null) ...[const SizedBox(height: 16), ErrorBanner(_error!)],
        const SizedBox(height: 20),
        LoadingButton(loading: _loading, label: 'Entrar', onPressed: _submit),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _loading
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => ForgotPasswordPage(auth: widget.auth, initialEmail: _email.text)),
                  ),
          child: const Text('Esqueci minha senha'),
        ),
        TextButton(
          onPressed: _loading
              ? null
              : () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => RegisterPage(auth: widget.auth)),
                  ),
          child: const Text('Não tem conta? Cadastre-se'),
        ),
      ],
    );
  }
}
