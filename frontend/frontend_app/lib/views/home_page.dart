import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/home_viewmodel.dart';
import 'widgets/app_logo.dart';
import 'widgets/file_card.dart';
import 'widgets/toolbar.dart';

class HomePage extends StatefulWidget {
  final AuthViewModel auth;
  const HomePage({super.key, required this.auth});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeViewModel vm = HomeViewModel(widget.auth.api);

  @override
  void initState() {
    super.initState();
    vm.loadDownloads();
  }

  @override
  void dispose() {
    vm.dispose();
    super.dispose();
  }

  Future<void> _pickAndScan() async {
    final picked = await FilePicker.platform.pickFiles(withData: true);
    final file = picked?.files.single;
    if (file == null || file.bytes == null) return;
    vm.scanUpload(file.name, file.bytes!);
  }

  @override
  Widget build(BuildContext context) {
    final firstName = (widget.auth.user?.name ?? '').trim().split(' ').first;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const Row(mainAxisSize: MainAxisSize.min, children: [
          AppLogo(size: 30),
          SizedBox(width: 10),
          LogoWordmark(fontSize: 16),
        ]),
        actions: [_AccountMenu(auth: widget.auth)],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListenableBuilder(
            listenable: vm,
            builder: (context, _) => ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Hero(name: firstName, onPick: _pickAndScan),
                const SizedBox(height: 28),
                const _SectionTitle(
                  title: 'Downloads recentes',
                  subtitle: 'Pasta Downloads do computador onde o servidor roda',
                ),
                const SizedBox(height: 12),
                ScanToolbar(
                  loading: vm.loading,
                  minutes: vm.minutes,
                  onRefresh: vm.loadDownloads,
                  onMinutesChanged: vm.setMinutes,
                ),
                const SizedBox(height: 14),
                if (vm.loading) const LinearProgressIndicator(),
                if (vm.listError != null)
                  Card(
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        vm.listError!,
                        style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer),
                      ),
                    ),
                  ),
                if (!vm.loading && vm.listError == null && vm.downloads.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Nenhum arquivo baixado nesse período.', style: TextStyle(color: AppColors.muted)),
                  ),
                for (final d in vm.downloads)
                  FileCard(
                    name: d.name,
                    subtitle: formatSize(d.size),
                    result: vm.resultFor(d.name),
                    onScan: () => vm.scanDownload(d.name),
                  ),
                if (vm.uploadedNames.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const _SectionTitle(title: 'Arquivos enviados', subtitle: 'Escolhidos manualmente'),
                  const SizedBox(height: 12),
                  for (final n in vm.uploadedNames)
                    FileCard(name: n, subtitle: 'upload manual', result: vm.resultFor(n)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  final String name;
  final VoidCallback onPick;
  const _Hero({required this.name, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.deepBlue, AppColors.surface],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.cyan.withValues(alpha: 0.25)),
        boxShadow: [BoxShadow(color: AppColors.cyan.withValues(alpha: 0.08), blurRadius: 30)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          name.isEmpty ? 'Olá!' : 'Olá, $name!',
          style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          'Escaneie qualquer arquivo com dezenas de antivírus antes de abrir.',
          style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          onPressed: onPick,
          icon: const Icon(Icons.upload_file),
          label: const Text('Escolher arquivo'),
        ),
      ]),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;
  const _SectionTitle({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
      const SizedBox(height: 2),
      Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.muted)),
    ]);
  }
}

class _AccountMenu extends StatelessWidget {
  final AuthViewModel auth;
  const _AccountMenu({required this.auth});

  @override
  Widget build(BuildContext context) {
    final user = auth.user;
    return PopupMenuButton<String>(
      tooltip: 'Conta',
      onSelected: (value) {
        if (value == 'logout') auth.logout();
      },
      itemBuilder: (_) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user?.name ?? '', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.text)),
              Text(user?.email ?? '', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.muted)),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'logout',
          child: Row(children: [Icon(Icons.logout, size: 20), SizedBox(width: 12), Text('Sair')]),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: const BoxDecoration(shape: BoxShape.circle, gradient: AppColors.brandGradient),
          child: Text(
            user?.initial ?? '?',
            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w800),
          ),
        ),
      ),
    );
  }
}
