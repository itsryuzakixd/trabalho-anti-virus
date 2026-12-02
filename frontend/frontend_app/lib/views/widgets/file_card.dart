import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../models/scan_result.dart';
import 'result_view.dart';

class FileCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final ScanResult? result;
  final VoidCallback? onScan;

  const FileCard({super.key, required this.name, required this.subtitle, this.result, this.onScan});

  @override
  Widget build(BuildContext context) {
    final r = result;
    final busy = r?.isBusy ?? false;
    final small = Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.muted);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.cyan.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.insert_drive_file_outlined, color: AppColors.cyan),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(name, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: small),
              ]),
            ),
            if (onScan != null) ...[
              const SizedBox(width: 8),
              FilledButton.tonal(onPressed: busy ? null : onScan, child: const Text('Escanear')),
            ],
          ]),
          if (busy) ...[
            const SizedBox(height: 12),
            ClipRRect(borderRadius: BorderRadius.circular(4), child: const LinearProgressIndicator(minHeight: 4)),
            const SizedBox(height: 6),
            Text(
              r!.status == ScanStatus.queued
                  ? 'Arquivo novo para o VirusTotal, aguardando análise...'
                  : 'Calculando hash e consultando...',
              style: small,
            ),
          ],
          if (r?.status == ScanStatus.error) ...[
            const SizedBox(height: 10),
            Text(r!.error ?? 'Erro', style: const TextStyle(color: AppColors.danger)),
          ],
          if (r?.status == ScanStatus.done) ResultView(result: r!),
        ]),
      ),
    );
  }
}
