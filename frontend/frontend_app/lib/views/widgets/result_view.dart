import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/scan_result.dart';

class ResultView extends StatelessWidget {
  final ScanResult result;
  const ResultView({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final s = result.stats ?? const ScanStats({});
    final harmless = s.counts['harmless'] ?? 0;
    final undetected = s.counts['undetected'] ?? 0;

    final (label, color, icon) = s.malicious > 0
        ? ('Malicioso: ${s.malicious} de ${s.total} motores detectaram', AppColors.danger, Icons.gpp_bad_outlined)
        : s.suspicious > 0
            ? ('Suspeito: ${s.suspicious} de ${s.total} motores', AppColors.warning, Icons.warning_amber_rounded)
            : ('Limpo: nenhuma detecção em ${s.total} motores', AppColors.success, Icons.verified_user_outlined);

    final small = Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.muted);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            _StatChip('Malicioso', s.malicious, AppColors.danger),
            _StatChip('Suspeito', s.suspicious, AppColors.warning),
            _StatChip('Inofensivo', harmless, AppColors.success),
            _StatChip('Não detectado', undetected, AppColors.muted),
          ]),
          if (result.sha256 != null) ...[
            const SizedBox(height: 12),
            SelectableText('SHA-256: ${result.sha256}', style: small?.copyWith(fontFamily: 'monospace')),
          ],
          if (result.link != null) ...[
            const SizedBox(height: 4),
            SelectableText('Relatório: ${result.link}', style: small?.copyWith(color: AppColors.cyan)),
          ],
        ]),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _StatChip(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: '$value ', style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          TextSpan(text: label, style: TextStyle(color: AppColors.text.withValues(alpha: 0.85))),
        ]),
        style: const TextStyle(fontSize: 12.5),
      ),
    );
  }
}
