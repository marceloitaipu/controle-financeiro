// lib/features/backup/presentation/pages/backup_page.dart

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/app_dialog.dart';
import '../../../../shared/providers/currency_provider.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../../../notifications/presentation/providers/notification_preferences_provider.dart';
import '../../domain/backup_file.dart';
import '../../domain/data_snapshot.dart';
import '../providers/backup_providers.dart';
import '../widgets/snapshot_table.dart';

/// Guarda todos os dados num arquivo e restaura a partir dele.
class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends ConsumerState<BackupPage> {
  String? _busy;
  String? _error;
  BackupFile? _saved;

  /// Arquivo escolhido para restaurar e os dados de agora, para comparar.
  BackupFile? _chosen;
  DataSnapshot? _current;
  DataSnapshot? _restored;

  Future<void> _run(String message, Future<void> Function() action) async {
    setState(() {
      _busy = message;
      _error = null;
    });
    String? error;
    try {
      await action();
    } on AppException catch (e) {
      error = e.message;
    } on FormatException catch (e) {
      error = e.message;
    } catch (e, st) {
      AppLogger.error('Backup', e, st);
      error = 'Não foi possível concluir. Tente de novo.';
    }
    if (mounted) {
      setState(() {
        _busy = null;
        _error = error;
      });
    }
  }

  Future<void> _backup() => _run('Lendo os dados do servidor…', () async {
        final file = await ref.read(backupServiceProvider).create();
        if (await saveBackupFile(file)) _saved = file;
      });

  Future<void> _choose() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (files.isEmpty) return;
    await _run('Conferindo o arquivo…', () async {
      _chosen = _current = _restored = null;
      final file = BackupFile.parse(await files.first.readAsBytes());
      final service = ref.read(backupServiceProvider);
      if (file.userId != service.userId) {
        throw const ValidationException('Este backup é de outra conta.');
      }
      _current = await service.readAll();
      _chosen = file;
    });
  }

  Future<void> _restore(SnapshotDiff diff) async {
    final file = _chosen!;
    final confirmed = await AppDialog.confirm(
      context,
      title: 'Restaurar este backup?',
      message: 'Tudo volta a ser como em '
          '${DateFormatter.dateTime(file.createdAt)}.'
          '${diff.removed.isEmpty ? '' : ' O que foi criado depois disso '
              '(${diff.removed.length}) será apagado.'}\n\n'
          'Antes, o app guarda um backup de como está agora.',
      confirmLabel: 'Restaurar',
      isDestructive: true,
    );
    if (confirmed != true || !mounted) return;
    await _run('Restaurando. Não feche o app…', () async {
      final service = ref.read(backupServiceProvider);
      if (!await saveBackupFile(await service.create())) {
        throw const CancelledException(
          'Restauração cancelada: o backup de agora não foi guardado.',
        );
      }
      _restored = await service.restore(file);
      ref
        ..invalidate(themeModeProvider)
        ..invalidate(monthStartDayProvider)
        ..invalidate(currencyProvider)
        ..invalidate(notificationPreferencesProvider);
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = _busy;
    final saved = _saved;
    final chosen = _chosen;
    final current = _current;
    final restored = _restored;
    final diff = chosen == null ? null : current?.diff(chosen.snapshot);
    final samePreferences = chosen == null ||
        ref.read(backupServiceProvider).samePreferences(chosen);

    return PopScope(
      canPop: busy == null,
      child: Scaffold(
        appBar: AppBar(title: const Text('Backup')),
        body: ListView(
          padding: AppSpacing.pagePadding,
          children: [
            if (busy != null) ...[
              const LinearProgressIndicator(),
              AppSpacing.vSm,
              Text(busy),
              AppSpacing.vLg,
            ],
            if (_error != null) ...[
              CheckResult(ok: false, text: _error!),
              AppSpacing.vLg,
            ],
            _Section(
              title: 'Fazer backup',
              children: [
                const Text(
                  'Guarda num arquivo todas as contas, lançamentos, '
                  'categorias, contas fixas, cartões, metas, orçamentos e '
                  'configurações. O arquivo tem os seus dados financeiros: '
                  'guarde num lugar só seu.',
                ),
                AppSpacing.vMd,
                FilledButton.icon(
                  onPressed: busy == null ? _backup : null,
                  icon: const Icon(Icons.save_alt_rounded),
                  label: const Text('Fazer backup agora'),
                ),
                if (saved != null) ...[
                  AppSpacing.vLg,
                  CheckResult(
                    ok: true,
                    text: 'Backup conferido. Código ${saved.code}, arquivo '
                        '${saved.fileName}',
                  ),
                  AppSpacing.vSm,
                  SnapshotTable(before: saved.snapshot),
                ],
              ],
            ),
            AppSpacing.vLg,
            _Section(
              title: 'Restaurar',
              children: [
                const Text(
                  'Deixa os dados como estavam num backup. O app mostra o que '
                  'vai mudar antes de gravar qualquer coisa.',
                ),
                AppSpacing.vMd,
                OutlinedButton.icon(
                  onPressed: busy == null ? _choose : null,
                  icon: const Icon(Icons.folder_open_rounded),
                  label: const Text('Escolher arquivo de backup'),
                ),
                if (chosen != null && restored != null) ...[
                  AppSpacing.vLg,
                  CheckResult(
                    ok: restored.checksum == chosen.snapshot.checksum,
                    text: restored.checksum == chosen.snapshot.checksum
                        ? 'Restauração conferida: os dados são iguais aos do '
                            'backup ${chosen.code}.'
                        : 'Os dados não ficaram iguais aos do backup. Algo '
                            'pode ter sido lançado durante a restauração. '
                            'Confira a tabela e, se preciso, restaure de novo.',
                  ),
                  AppSpacing.vSm,
                  SnapshotTable(before: chosen.snapshot, after: restored),
                ] else if (chosen != null && diff != null) ...[
                  AppSpacing.vLg,
                  Text(
                    'Backup de ${DateFormatter.dateTime(chosen.createdAt)}, '
                    'código ${chosen.code}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  AppSpacing.vSm,
                  if (diff.isEmpty && samePreferences)
                    const CheckResult(
                      ok: true,
                      text: 'Os dados de agora já são iguais aos do backup.',
                    )
                  else ...[
                    Text('Recriar: ${diff.added.length}'),
                    Text('Voltar ao valor antigo: ${diff.changed.length}'),
                    Text('Apagar (criados depois): ${diff.removed.length}'),
                    if (!samePreferences)
                      const Text(
                        'Voltar as preferências deste aparelho (tema, início '
                        'do mês, moeda e lembretes)',
                      ),
                    AppSpacing.vMd,
                    FilledButton.icon(
                      onPressed: busy == null ? () => _restore(diff) : null,
                      icon: const Icon(Icons.restore_rounded),
                      label: const Text('Restaurar este backup'),
                    ),
                  ],
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: AppSpacing.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              AppSpacing.vSm,
              ...children,
            ],
          ),
        ),
      );
}
