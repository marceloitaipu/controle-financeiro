// lib/features/categories/presentation/pages/subcategory_setup_page.dart

import 'package:cloud_firestore/cloud_firestore.dart' show FirebaseException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_logger.dart';
import '../../../backup/domain/backup_file.dart';
import '../../../backup/domain/data_snapshot.dart';
import '../../../backup/presentation/providers/backup_providers.dart';
import '../../../backup/presentation/widgets/snapshot_table.dart';
import '../../data/subcategory_setup.dart';
import '../providers/category_providers.dart';
import '../widgets/category_icon_box.dart';

/// Adiciona as subcategorias sugeridas em três passos: ver o que entra,
/// guardar um backup e gravar, com a conferência dos dados no fim.
class SubcategorySetupPage extends ConsumerStatefulWidget {
  const SubcategorySetupPage({super.key});

  @override
  ConsumerState<SubcategorySetupPage> createState() =>
      _SubcategorySetupPageState();
}

class _SubcategorySetupPageState extends ConsumerState<SubcategorySetupPage> {
  String? _busy;
  String? _error;
  SubcategoryPlan? _plan;
  BackupFile? _backup;
  int? _created;
  DataSnapshot? _before;
  DataSnapshot? _after;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPlan());
  }

  Future<void> _run(String message, Future<void> Function() action) async {
    if (!mounted) return;
    setState(() {
      _busy = message;
      _error = null;
    });
    String? error;
    try {
      await action();
    } on AppException catch (e) {
      error = e.message;
    } on FirebaseException catch (e, st) {
      AppLogger.error('Subcategorias sugeridas', e, st);
      error = e.code == 'permission-denied'
          ? 'O servidor recusou. As regras novas do Firestore precisam ser '
              'publicadas antes.'
          : 'Não foi possível concluir. Tente de novo.';
    } catch (e, st) {
      AppLogger.error('Subcategorias sugeridas', e, st);
      error = 'Não foi possível concluir. Tente de novo.';
    }
    if (mounted) {
      setState(() {
        _busy = null;
        _error = error;
      });
    }
  }

  Future<void> _loadPlan() => _run('Lendo as categorias…', () async {
        _plan = await ref.read(subcategorySetupProvider).plan();
      });

  Future<void> _makeBackup() => _run('Lendo os dados do servidor…', () async {
        final file = await ref.read(backupServiceProvider).create();
        if (await saveBackupFile(file)) _backup = file;
      });

  Future<void> _apply() => _run('Gravando. Não feche o app…', () async {
        final service = ref.read(backupServiceProvider);
        final before = await service.readAll();
        if (before.checksum != _backup!.snapshot.checksum) {
          _backup = null;
          throw const ConflictException(
            'Os dados mudaram depois do backup. Faça outro e continue.',
          );
        }
        _created = await ref.read(subcategorySetupProvider).apply();
        _before = before;
        _after = await service.readAll();
      });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final busy = _busy;
    final plan = _plan;
    final before = _before, after = _after;

    return PopScope(
      canPop: busy == null,
      child: Scaffold(
        appBar: AppBar(title: const Text('Subcategorias sugeridas')),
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
              if (plan == null)
                TextButton(
                  onPressed: _loadPlan,
                  child: const Text('Tentar de novo'),
                ),
              AppSpacing.vLg,
            ],
            if (before != null && after != null)
              ..._result(before, after)
            else if (plan != null)
              ..._steps(plan, text, busy == null),
          ],
        ),
      ),
    );
  }

  List<Widget> _steps(SubcategoryPlan plan, TextTheme text, bool enabled) {
    final total = plan.toCreate.values.fold(0, (n, list) => n + list.length);
    final backup = _backup;
    return [
      const Text(
        'Só entram subcategorias novas. Nenhuma categoria, lançamento, saldo '
        'ou conta fixa muda, e os lançamentos antigos ficam sem subcategoria '
        'até você escolher uma.',
      ),
      AppSpacing.vLg,
      Text('1. O que entra', style: text.titleMedium),
      AppSpacing.vXs,
      Text(
        total == 0
            ? 'Todas as sugestões já existem.'
            : '$total subcategorias em ${plan.toCreate.length} categorias.',
      ),
      for (final MapEntry(key: category, value: subs) in plan.toCreate.entries)
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          shape: const Border(),
          leading: CategoryIconBox(icon: category.icon, color: category.color),
          title: Text(category.name),
          subtitle: Text(
            subs.length == 1
                ? '1 subcategoria'
                : '${subs.length} subcategorias',
          ),
          children: [
            for (final s in subs)
              ListTile(
                dense: true,
                leading: CategoryIconBox(
                  icon: s.icon,
                  color: s.colorIn(category),
                  size: 32,
                ),
                title: Text(s.name),
              ),
          ],
        ),
      if (plan.missingCategories.isNotEmpty) ...[
        AppSpacing.vSm,
        CheckResult(
          ok: false,
          text: 'Você não tem estas categorias, e elas não serão criadas: '
              '${plan.missingCategories.join(', ')}.',
        ),
      ],
      AppSpacing.vXl,
      Text('2. Backup', style: text.titleMedium),
      AppSpacing.vSm,
      if (backup == null)
        OutlinedButton.icon(
          onPressed: enabled ? _makeBackup : null,
          icon: const Icon(Icons.save_alt_rounded),
          label: const Text('Fazer backup agora'),
        )
      else ...[
        CheckResult(
          ok: true,
          text: 'Backup conferido. Código ${backup.code}, arquivo '
              '${backup.fileName}',
        ),
        AppSpacing.vSm,
        SnapshotTable(before: backup.snapshot),
      ],
      AppSpacing.vXl,
      Text('3. Gravar e conferir', style: text.titleMedium),
      AppSpacing.vSm,
      FilledButton.icon(
        onPressed: enabled && backup != null ? _apply : null,
        icon: const Icon(Icons.account_tree_outlined),
        label: Text(
          total == 0 ? 'Concluir' : 'Adicionar $total subcategorias',
        ),
      ),
      if (backup == null) ...[
        AppSpacing.vXs,
        Text('Faça o backup para liberar.', style: text.bodySmall),
      ],
      AppSpacing.vXl3,
    ];
  }

  List<Widget> _result(DataSnapshot before, DataSnapshot after) {
    final unexpected = SubcategorySetup.unexpectedChanges(before, after);
    final touched = [
      ...unexpected.added,
      ...unexpected.changed,
      ...unexpected.removed,
    ];
    return [
      CheckResult(
        ok: touched.isEmpty,
        text: touched.isEmpty
            ? '$_created subcategorias adicionadas. Todo o resto está '
                'exatamente igual, documento por documento.'
            : 'As subcategorias entraram, mas ${touched.length} outros dados '
                'mudaram ao mesmo tempo. Pode ter sido outro aparelho. '
                'Confira antes de continuar; se algo estiver errado, restaure '
                'o backup ${_backup?.code} em Configurações > Backup.',
      ),
      for (final path in touched.take(20)) Text(path),
      AppSpacing.vLg,
      SnapshotTable(before: before, after: after),
      AppSpacing.vXl,
      FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Pronto'),
      ),
    ];
  }
}
