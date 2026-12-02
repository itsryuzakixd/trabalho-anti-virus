const minPasswordLength = 8;

String? validateName(String? v) {
  final s = (v ?? '').trim();
  if (s.length < 2) return 'Informe seu nome.';
  return null;
}

String? validateEmail(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return 'Informe seu e-mail.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) return 'E-mail inválido.';
  return null;
}

String? validatePassword(String? v) {
  if ((v ?? '').length < minPasswordLength) return 'Mínimo de $minPasswordLength caracteres.';
  return null;
}

String? validateRequired(String? v, {String message = 'Campo obrigatório.'}) =>
    (v ?? '').isEmpty ? message : null;

String? validateCode(String? v) =>
    RegExp(r'^\d{6}$').hasMatch((v ?? '').trim()) ? null : 'O código tem 6 dígitos.';

String? Function(String?) validateSame(String Function() other) =>
    (v) => v == other() ? null : 'As senhas não coincidem.';
