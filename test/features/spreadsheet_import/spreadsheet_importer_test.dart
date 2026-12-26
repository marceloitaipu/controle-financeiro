import 'package:controle_financeiro/features/fixed_bills/domain/fixed_bill.dart';
import 'package:controle_financeiro/features/spreadsheet_import/data/spreadsheet_importer.dart';
import 'package:controle_financeiro/features/spreadsheet_import/domain/spreadsheet_parser.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final data = SpreadsheetData(
    bills: const [
      ImportedBill(
        name: 'Luz',
        type: TransactionType.expense,
        categoryName: 'Moradia',
        expectedAmount: 110000,
      ),
      ImportedBill(
        name: 'Salário',
        type: TransactionType.income,
        categoryName: 'Salário',
        expectedAmount: 0,
      ),
    ],
    entries: [
      ImportedEntry(
          date: DateTime(2027, 1, 10), billName: 'Luz', amount: 108000),
      ImportedEntry(
          date: DateTime(2027, 1, 10), billName: 'Luz', amount: 108000),
      ImportedEntry(
          date: DateTime(2027, 1, 5), billName: 'Salário', amount: 800000),
    ],
    skippedRows: 0,
  );

  test('grava contas, categorias e lançamentos; repetir não duplica', () async {
    final db = FakeFirebaseFirestore();
    await db
        .collection('users')
        .doc('u1')
        .collection('accounts')
        .doc('acc')
        .set({'balance': 5000});
    final importer = SpreadsheetImporter(db, 'u1');

    final first = await importer.run(
      data: data,
      accountId: 'acc',
      categories: const [],
      existingBills: const [],
    );
    expect(first.newBills, 2);
    expect(first.newCategories, 2);
    expect(first.entries, 3);

    final user = db.collection('users').doc('u1');
    final txs = await user.collection('transactions').get();
    expect(txs.docs, hasLength(3), reason: 'linhas iguais viram -1 e -2');
    final luz = txs.docs.firstWhere((d) => d.id.contains('luz'));
    expect(luz['balanceApplied'], isFalse);
    expect(luz['fixedBillId'], isNotNull);
    expect(luz['type'], 'expense');

    // Editado no app depois de importado.
    await luz.reference.update({'subcategoryId': '${luz['categoryId']}_luz'});

    // Segunda importação com as contas já existentes.
    final bills = (await user.collection('fixed_bills').get()).docs;
    expect(bills, hasLength(2));
    await importer.run(
      data: data,
      accountId: 'acc',
      categories: const [],
      existingBills: [
        for (final d in bills) FixedBill.fromMap(d.id, d.data()),
      ],
    );
    expect((await user.collection('transactions').get()).docs, hasLength(3));
    expect((await user.collection('fixed_bills').get()).docs, hasLength(2));
    expect((await luz.reference.get())['subcategoryId'], endsWith('_luz'),
        reason: 'reimportar não desfaz a edição');
    final acc = await user.collection('accounts').doc('acc').get();
    expect(acc['balance'], 5000, reason: 'importação não mexe no saldo');
  });
}
