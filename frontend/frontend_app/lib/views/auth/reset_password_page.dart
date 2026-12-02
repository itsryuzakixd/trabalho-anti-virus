import 'package:flutter/material.dart';

import '../../core/validators.dart';
import '../../services/api_service.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'auth_widgets.dart';

/// Passo 2 da recuperação: código recebido + nova senha.
class ResetPasswordPage extends StatefulWidget {
  final AuthViewModel auth;
  final String email;

  /// Só vem preenchido quando o backend está em modo de teste (DEV_SHOW_RESET_CODE=true).
  final String? devCode;

  const ResetPasswordPage({super.key, required this.auth, required this.email, this.devCode});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final msg = await widget.auth.resetPassword(widget.email, _code.text, _password.text);
      messenger.showSnackBar(SnackBar(content: Text(msg)));
      navigator.popUntil((route) => route.isFirst); // volta para o login
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dev = widget.devCode;
    return AuthScaffold(
      title: 'Nova senha',
      subtitle: 'Digite o código enviado para ${widget.email} e escolha uma nova senha.',
      children: [
        if (dev != null) ...[
          Card(
            color: Theme.of(context).colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                const Icon(Icons.bug_report_outlined),
                const SizedBox(width: 8),
                Expanded(child: Text('Modo de teste: seu código é $dev')),
                TextButton(onPressed: () => setState(() => _code.text = dev), child: const Text('Preencher')),
              ]),
            ),
          ),
          const SizedBox(height: 16),
        ],
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: _code,
                label: 'Código de 6 dígitos',
                icon: Icons.pin_outlined,
                keyboardType: TextInputType.number,
                maxLength: 6,
                validator: validateCode,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _password,
                label: 'Nova senha',
                textInputAction: TextInputAction.next,
                validator: validatePassword,
              ),
              const SizedBox(height: 16),
              PasswordField(
                controller: _confirm,
                label: 'Confirmar nova senha',
                validator: validateSame(() => _password.text),
                onSubmitted: _submit,
              ),
            ],
          ),
        ),
        if (_error != null) ...[const SizedBox(height: 16), ErrorBanner(_error!)],
        const SizedBox(height: 20),
        LoadingButton(loading: _loading, label: 'Alterar senha', onPressed: _submit),
      ],
    );
  }
}
