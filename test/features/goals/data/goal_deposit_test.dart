// test/features/goals/data/goal_deposit_test.dart

import 'package:controle_financeiro/features/goals/data/datasources/goal_remote_datasource.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('repetir o mesmo depósito não soma duas vezes', () async {
    final firestore = FakeFirebaseFirestore();
    final goal = firestore.doc('users/u/goals/g');
    await goal.set({
      'currentAmount': 1000,
      'targetAmount': 5000,
      'status': 'active',
    });
    final ds = GoalRemoteDataSourceImpl(firestore: firestore);
    Future<List<Object?>> saved() async {
      final data = (await goal.get()).data()!;
      return [data['currentAmount'], data['status']];
    }

    await ds.addProgress('u', 'g', 9000, depositId: 'a');
    expect(await saved(), [10000, 'completed']);

    await ds.addProgress('u', 'g', 9000, depositId: 'a');
    expect(await saved(), [10000, 'completed']);

    await ds.addProgress('u', 'g', 500, depositId: 'a');
    expect(await saved(), [1500, 'active'], reason: 'valor corrigido');

    await ds.addProgress('u', 'g', 500, depositId: 'b');
    expect(await saved(), [2000, 'active']);
  });
}
