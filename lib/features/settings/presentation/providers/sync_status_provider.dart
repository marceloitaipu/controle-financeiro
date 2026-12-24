// lib/features/settings/presentation/providers/sync_status_provider.dart

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../shared/providers/firebase_providers.dart';

part 'sync_status_provider.g.dart';

/// O que o servidor tem para o usuário atual. Dois aparelhos com a mesma
/// conta e em dia mostram os mesmos valores.
typedef SyncStatus = ({String accountCode, int transactions});

/// Pergunta direto ao servidor, sem usar o que está guardado no aparelho.
@riverpod
Future<SyncStatus> syncStatus(Ref ref) async {
  final userId = ref.watch(currentUserIdProvider);
  final result = await ref
      .watch(currentUserRefProvider)
      .collection('transactions')
      .count()
      .get()
      .timeout(const Duration(seconds: 15));
  return (
    // Só o começo: basta para comparar.
    accountCode: userId.length <= 6 ? userId : userId.substring(0, 6),
    transactions: result.count ?? 0,
  );
}
