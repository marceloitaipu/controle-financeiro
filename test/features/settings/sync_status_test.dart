import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:controle_financeiro/features/settings/presentation/providers/sync_status_provider.dart';
import 'package:controle_financeiro/features/transactions/data/models/transaction_model.dart';
import 'package:controle_financeiro/shared/providers/firebase_providers.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sincronização mostra a conta e quantos lançamentos o servidor tem',
      () async {
    final firestore = FakeFirebaseFirestore();
    final user = firestore.collection('users').doc('abcdefghij');
    await user.collection('transactions').add({'amount': 1});
    await user.collection('transactions').add({'amount': 2});
    final container = ProviderContainer(overrides: [
      firebaseFirestoreProvider.overrideWithValue(firestore),
      currentUserIdOrNullProvider.overrideWithValue('abcdefghij'),
    ]);
    addTearDown(container.dispose);
    container.listen(syncStatusProvider, (_, __) {});
    expect(
      await container.read(syncStatusProvider.future),
      (accountCode: 'abcdef', transactions: 2),
    );
  });

  test('lançamento ainda não confirmado pelo servidor não derruba a lista',
      () async {
    final doc = FakeFirebaseFirestore().collection('t').doc('1');
    await doc.set({
      'userId': 'u',
      'type': 'expense',
      'amount': 100,
      'date': Timestamp.fromDate(DateTime(2026, 12, 25)),
      'description': 'Escola',
      'accountId': 'a',
      'status': 'pending',
      'createdAt': null,
    });
    final t = TransactionModel.fromFirestore(await doc.get());
    expect(t.description, 'Escola');
  });
}
