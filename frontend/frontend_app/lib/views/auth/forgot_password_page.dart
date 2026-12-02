import 'package:flutter/material.dart';

import '../../core/validators.dart';
import '../../services/api_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'auth_widgets.dart';
import 'reset_password_page.dart';

/// Passo 1 da recuperação: pede o e-mail e dispara o código.
class ForgotPasswordPage extends StatefulWidget {
  final AuthViewModel auth;
  final String initialEmail;
  const ForgotPasswordPage({super.key, required this.auth, this.initialEmail = ''});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _email = TextEditingController(text: widget.initialEmail);
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final devCode = await widget.auth.forgotPassword(_email.text);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ResetPasswordPage(auth: widget.auth, email: _email.text.trim(), devCode: devCode),
        ),
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'Recuperar senha',
      subtitle: 'Informe o e-mail da sua conta. Enviaremos um código de 6 dígitos.',
      children: [
        Form(
          key: _form,
          child: AppTextField(
            controller: _email,
            label: 'E-mail',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            textInputAction: TextInputAction.done,
            validator: validateEmail,
            onSubmitted: _submit,
          ),
        ),
        if (_error != null) ...[const SizedBox(height: 16), ErrorBanner(_error!)],
        const SizedBox(height: 20),
        LoadingButton(loading: _loading, label: 'Enviar código', onPressed: _submit),
        const SizedBox(height: 8),
        TextButton(
          onPressed: _loading ? null : () => Navigator.of(context).pop(),
          child: const Text('Voltar ao login'),
        ),
      ],
    );
  }
}
