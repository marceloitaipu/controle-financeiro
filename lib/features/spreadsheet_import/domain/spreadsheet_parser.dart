// lib/features/spreadsheet_import/domain/spreadsheet_parser.dart

import '../../../core/utils/xlsx_reader.dart';
import '../../transactions/domain/entities/transaction.dart';

/// Conta da aba "Contas" da planilha.
final class ImportedBill {
  const ImportedBill({
    required this.name,
    required this.type,
    required this.categoryName,
    required this.expectedAmount,
  });

  final String name;
  final TransactionType type;
  final String? categoryName;

  /// Valor base em centavos (0 quando a planilha não tem valor).
  final int expectedAmount;
}

/// Linha da aba "Lançamentos".
final class ImportedEntry {
  const ImportedEntry({
    required this.date,
    required this.billName,
    required this.amount,
    this.note,
  });

  final DateTime date;
  final String billName;

  /// Valor em centavos, sempre positivo.
  final int amount;
  final String? note;
}

/// Resultado da leitura da planilha.
final class SpreadsheetData {
  const SpreadsheetData({
    required this.bills,
    required this.entries,
    required this.skippedRows,
  });

  final List<ImportedBill> bills;
  final List<ImportedEntry> entries;

  /// Linhas de lançamento ignoradas (sem data, conta ou valor válidos, ou
  /// com uma conta que não está na aba Contas).
  final int skippedRows;
}

/// Lê a planilha "Gastos pessoais": aba Contas (Conta, Tipo, Categoria,
/// Valor base) e aba Lançamentos (Data, Conta, Valor, ..., Observação).
abstract final class SpreadsheetParser {
  static SpreadsheetData parseBytes(List<int> bytes) =>
      parse(XlsxReader.read(bytes));

  static SpreadsheetData parse(Map<String, List<List<Object?>>> sheets) {
    final billRows = _sheet(sheets, 'contas');
    final entryRows =
        _sheet(sheets, 'lançamentos') ?? _sheet(sheets, 'lancamentos');
    if (billRows == null) {
      throw const FormatException('A planilha não tem a aba "Contas".');
    }

    final bills = <ImportedBill>[];
    final h = _headerIndex(billRows, 'conta');
    if (h == null) {
      throw const FormatException('Não achei o cabeçalho da aba "Contas".');
    }
    final cols = _columns(billRows[h]);
    final cName = cols['conta'] ?? 0;
    final cType = cols['tipo'] ?? 1;
    final cCat = cols['categoria'] ?? 2;
    final cBase = cols['valor base'] ?? 3;
    final seen = <String>{};
    for (final row in billRows.skip(h + 1)) {
      final name = _str(_at(row, cName));
      if (name == null || !seen.add(name.toLowerCase())) continue;
      final type = _str(_at(row, cType))?.toLowerCase() ?? '';
      bills.add(ImportedBill(
        name: name,
        type: type.startsWith('entrada')
            ? TransactionType.income
            : TransactionType.expense,
        categoryName: _str(_at(row, cCat)),
        expectedAmount: _cents(_at(row, cBase)) ?? 0,
      ));
    }

    final entries = <ImportedEntry>[];
    var skipped = 0;
    if (entryRows != null) {
      final eh = _headerIndex(entryRows, 'data');
      if (eh != null) {
        final ecols = _columns(entryRows[eh]);
        final cDate = ecols['data'] ?? 0;
        final cBill = ecols['conta'] ?? 1;
        final cValue = ecols['valor'] ?? 2;
        final cNote = ecols['observação'] ?? ecols['observacao'];
        final known = {for (final b in bills) b.name.toLowerCase(): b.name};
        for (final row in entryRows.skip(eh + 1)) {
          final rawDate = _at(row, cDate);
          final rawBill = _str(_at(row, cBill));
          final rawValue = _at(row, cValue);
          if (rawDate == null && rawBill == null && rawValue == null) continue;
          final date = _date(rawDate);
          final amount = _cents(rawValue);
          final bill = rawBill == null ? null : known[rawBill.toLowerCase()];
          if (date == null || amount == null || amount == 0 || bill == null) {
            skipped++;
            continue;
          }
          entries.add(ImportedEntry(
            date: date,
            billName: bill,
            amount: amount.abs(),
            note: cNote == null ? null : _str(_at(row, cNote)),
          ));
        }
      }
    }
    return SpreadsheetData(
        bills: bills, entries: entries, skippedRows: skipped);
  }

  static List<List<Object?>>? _sheet(
    Map<String, List<List<Object?>>> sheets,
    String name,
  ) {
    for (final e in sheets.entries) {
      if (e.key.trim().toLowerCase() == name) return e.value;
    }
    return null;
  }

  /// Primeira linha cuja coluna A é [first] (sem diferenciar maiúsculas).
  static int? _headerIndex(List<List<Object?>> rows, String first) {
    for (var i = 0; i < rows.length && i < 30; i++) {
      if (_str(_at(rows[i], 0))?.toLowerCase() == first) return i;
    }
    return null;
  }

  static Map<String, int> _columns(List<Object?> header) => {
        for (var i = 0; i < header.length; i++)
          if (_str(header[i]) != null) _str(header[i])!.toLowerCase(): i,
      };

  static Object? _at(List<Object?> row, int i) =>
      i < row.length ? row[i] : null;

  static String? _str(Object? v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  /// Número ou texto ("1.080,00", "R$ 98") → centavos.
  static int? _cents(Object? v) {
    if (v is num) return (v * 100).round();
    var s = _str(v);
    if (s == null) return null;
    s = s.replaceAll(RegExp(r'[R$\s]'), '');
    if (s.contains(',')) s = s.replaceAll('.', '').replaceAll(',', '.');
    final n = num.tryParse(s);
    return n == null ? null : (n * 100).round();
  }

  /// Número de série do Excel ou texto "dd/mm/aaaa".
  static DateTime? _date(Object? v) {
    if (v is num) return v > 0 ? excelSerialToDate(v) : null;
    final s = _str(v);
    if (s == null) return null;
    final m = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{2,4})$').firstMatch(s);
    if (m != null) {
      var y = int.parse(m.group(3)!);
      if (y < 100) y += 2000;
      return DateTime(y, int.parse(m.group(2)!), int.parse(m.group(1)!));
    }
    final iso = DateTime.tryParse(s);
    return iso == null ? null : DateTime(iso.year, iso.month, iso.day);
  }
}
