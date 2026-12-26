// lib/features/spreadsheet_import/data/spreadsheet_importer.dart

import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:material_ui/material_ui.dart' show Icons;

import '../../categories/domain/entities/category.dart';
import '../../fixed_bills/domain/fixed_bill.dart';
import '../../transactions/data/models/transaction_model.dart';
import '../../transactions/domain/entities/transaction.dart';
import '../domain/spreadsheet_parser.dart';

/// Quantidades gravadas por uma importação.
final class ImportResult {
  const ImportResult({
    required this.newCategories,
    required this.newBills,
    required this.entries,
  });

  final int newCategories;
  final int newBills;
  final int entries;
}

/// Grava no Firestore o que foi lido da planilha.
///
/// Categorias e contas fixas já existentes (mesmo nome) são reaproveitadas.
/// Cada lançamento ganha um id derivado de data, conta e valor, então
/// importar a mesma planilha de novo não duplica nada, nem desfaz o que foi
/// editado (ex.: a subcategoria) num lançamento já importado. Os lançamentos
/// importados não mexem no saldo das contas bancárias.
final class SpreadsheetImporter {
  SpreadsheetImporter(this.firestore, this.userId);

  final FirebaseFirestore firestore;
  final String userId;

  DocumentReference<Map<String, dynamic>> get _user =>
      firestore.collection('users').doc(userId);

  Future<ImportResult> run({
    required SpreadsheetData data,
    required String accountId,
    required List<Category> categories,
    required List<FixedBill> existingBills,
  }) async {
    final writes = <void Function(WriteBatch)>[];
    final now = DateTime.now();

    // ── Categorias ────────────────────────────────────────────────────────
    final catIds = <String, String>{
      for (final c in categories) _key(c.type.name, c.name): c.id,
    };
    var newCategories = 0;
    String? categoryFor(ImportedBill b) {
      final name = b.categoryName;
      if (name == null) return null;
      final type = b.type == TransactionType.income
          ? CategoryType.income
          : CategoryType.expense;
      final key = _key(type.name, name);
      final existing = catIds[key];
      if (existing != null) return existing;
      final ref = _user.collection('categories').doc();
      catIds[key] = ref.id;
      newCategories++;
      final data = {
        'userId': userId,
        'name': name,
        'type': type.name,
        'colorHex': type == CategoryType.income ? '#2E7D32' : '#546E7A',
        'iconCodePoint': Icons.category_rounded.codePoint,
        'iconFontFamily': 'MaterialIcons',
        'isDefault': false,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      writes.add((b) => b.set(ref, data));
      return ref.id;
    }

    // ── Contas fixas ──────────────────────────────────────────────────────
    final billByName = {
      for (final b in existingBills) b.name.toLowerCase(): b,
    };
    var newBills = 0;
    for (final ib in data.bills) {
      if (billByName.containsKey(ib.name.toLowerCase())) continue;
      final ref = _user.collection('fixed_bills').doc();
      final bill = FixedBill(
        id: ref.id,
        name: ib.name,
        type: ib.type,
        expectedAmount: ib.expectedAmount,
        categoryId: categoryFor(ib),
        accountId: accountId,
      );
      billByName[ib.name.toLowerCase()] = bill;
      newBills++;
      writes.add((b) => b.set(ref, bill.toMap()));
    }

    // ── Lançamentos ───────────────────────────────────────────────────────
    final transactions = _user.collection('transactions');
    final imported = await transactions
        .where(FieldPath.documentId, isGreaterThanOrEqualTo: 'xlsx-')
        .where(FieldPath.documentId, isLessThan: 'xlsx.')
        .get();
    final importedIds = {for (final d in imported.docs) d.id};
    final seen = <String, int>{};
    for (final e in data.entries) {
      final bill = billByName[e.billName.toLowerCase()]!;
      final base = 'xlsx-${_ymd(e.date)}-${_slug(bill.name)}-${e.amount}';
      final n = (seen[base] ?? 0) + 1;
      seen[base] = n;
      final ref = transactions.doc('$base-$n');
      if (importedIds.contains(ref.id)) continue;
      final tx = Transaction(
        id: ref.id,
        userId: userId,
        type: bill.type,
        amount: e.amount,
        date: DateTime(e.date.year, e.date.month, e.date.day, 12),
        description: bill.name,
        accountId: accountId,
        categoryId: bill.categoryId,
        subcategoryId: bill.subcategoryId,
        notes: e.note,
        fixedBillId: bill.id,
        createdAt: now,
        balanceApplied: false,
      );
      final map = TransactionModel.fromEntity(tx).toFirestore(isCreate: true);
      writes.add((b) => b.set(ref, map));
    }

    // O Firestore aceita até 500 operações por lote.
    for (var i = 0; i < writes.length; i += 400) {
      final batch = firestore.batch();
      for (final w in writes.skip(i).take(400)) {
        w(batch);
      }
      await batch.commit();
    }

    return ImportResult(
      newCategories: newCategories,
      newBills: newBills,
      entries: data.entries.length,
    );
  }

  static String _key(String type, String name) =>
      '$type|${name.trim().toLowerCase()}';

  static String _ymd(DateTime d) =>
      '${d.year}${d.month.toString().padLeft(2, '0')}'
      '${d.day.toString().padLeft(2, '0')}';

  static const _accents = {
    'á': 'a',
    'à': 'a',
    'â': 'a',
    'ã': 'a',
    'é': 'e',
    'ê': 'e',
    'í': 'i',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ú': 'u',
    'ü': 'u',
    'ç': 'c',
  };

  static String _slug(String s) {
    final slug = s
        .toLowerCase()
        .split('')
        .map((c) => _accents[c] ?? c)
        .join()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return slug.isEmpty ? 'conta' : slug;
  }
}
