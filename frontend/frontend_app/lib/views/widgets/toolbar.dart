import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// Atualizar lista + filtro de período dos downloads.
class ScanToolbar extends StatelessWidget {
  final bool loading;
  final int minutes;
  final VoidCallback onRefresh;
  final ValueChanged<int> onMinutesChanged;

  const ScanToolbar({
    super.key,
    required this.loading,
    required this.minutes,
    required this.onRefresh,
    required this.onMinutesChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: loading ? null : onRefresh,
          icon: const Icon(Icons.refresh),
          label: const Text('Atualizar'),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: DropdownButton<int>(
            value: minutes,
            underline: const SizedBox.shrink(),
            dropdownColor: AppColors.surfaceHigh,
            borderRadius: BorderRadius.circular(12),
            iconEnabledColor: AppColors.cyan,
            items: const [
              DropdownMenuItem(value: 15, child: Text('Últimos 15 min')),
              DropdownMenuItem(value: 60, child: Text('Última hora')),
              DropdownMenuItem(value: 1440, child: Text('Últimas 24 h')),
            ],
            onChanged: (v) => v == null ? null : onMinutesChanged(v),
          ),
        ),
      ],
    );
  }
}
