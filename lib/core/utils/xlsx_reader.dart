// lib/core/utils/xlsx_reader.dart

import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:xml/xml.dart';

/// Leitor mínimo de .xlsx: devolve o valor de cada célula por aba.
///
/// Lê textos, números e o último valor calculado das fórmulas. Não lê
/// formatação. Basta para importar planilhas simples, sem depender de um
/// pacote de Excel inteiro.
abstract final class XlsxReader {
  /// Mapa nome da aba → linhas → células (String, num, bool ou null).
  static Map<String, List<List<Object?>>> read(List<int> bytes) {
    final zip = ZipDecoder().decodeBytes(bytes);

    final shared = <String>[];
    if (zip.findFile('xl/sharedStrings.xml') != null) {
      final doc = XmlDocument.parse(_utf8(zip, 'xl/sharedStrings.xml'));
      for (final si in doc.findAllElements('si')) {
        shared.add(si.findAllElements('t').map((t) => t.innerText).join());
      }
    }

    final rels = <String, String>{};
    if (zip.findFile('xl/_rels/workbook.xml.rels') != null) {
      final relsXml = _utf8(zip, 'xl/_rels/workbook.xml.rels');
      for (final r
          in XmlDocument.parse(relsXml).findAllElements('Relationship')) {
        final id = r.getAttribute('Id');
        final target = r.getAttribute('Target');
        if (id != null && target != null) rels[id] = target;
      }
    }

    final result = <String, List<List<Object?>>>{};
    final workbook = XmlDocument.parse(_utf8(zip, 'xl/workbook.xml'));
    for (final sheet in workbook.findAllElements('sheet')) {
      final name = sheet.getAttribute('name') ?? '';
      final relId = sheet.attributes
          .firstWhere(
            (a) => a.name.local == 'id',
            orElse: () => XmlAttribute(XmlName('id'), ''),
          )
          .value;
      var target = rels[relId];
      if (target == null) continue;
      target = target.startsWith('/') ? target.substring(1) : 'xl/$target';
      if (zip.findFile(target) == null) continue;
      result[name] = _readSheet(_utf8(zip, target), shared);
    }
    return result;
  }

  static String _utf8(Archive zip, String path) {
    final file = zip.findFile(path);
    if (file == null) throw const FormatException('Arquivo .xlsx inválido.');
    return const Utf8Codec().decode(file.content);
  }

  static List<List<Object?>> _readSheet(String xml, List<String> shared) {
    final rows = <List<Object?>>[];
    final doc = XmlDocument.parse(xml);
    for (final row in doc.findAllElements('row')) {
      final index =
          (int.tryParse(row.getAttribute('r') ?? '') ?? rows.length + 1) - 1;
      while (rows.length < index) {
        rows.add(const []);
      }
      final cells = <Object?>[];
      for (final c in row.findElements('c')) {
        final col = _column(c.getAttribute('r'));
        final value = _cellValue(c, shared);
        final at = col ?? cells.length;
        while (cells.length < at) {
          cells.add(null);
        }
        if (cells.length == at) {
          cells.add(value);
        } else {
          cells[at] = value;
        }
      }
      while (cells.isNotEmpty && cells.last == null) {
        cells.removeLast();
      }
      rows.add(cells);
    }
    return rows;
  }

  /// "C12" → 2 (base zero).
  static int? _column(String? ref) {
    if (ref == null) return null;
    var n = 0;
    for (final ch in ref.codeUnits) {
      if (ch < 65 || ch > 90) break;
      n = n * 26 + (ch - 64);
    }
    return n == 0 ? null : n - 1;
  }

  static Object? _cellValue(XmlElement c, List<String> shared) {
    final type = c.getAttribute('t');
    if (type == 'inlineStr') {
      final s = c.findAllElements('t').map((t) => t.innerText).join();
      return s.isEmpty ? null : s;
    }
    final v = c.getElement('v')?.innerText;
    if (v == null || v.isEmpty) return null;
    switch (type) {
      case 's':
        final i = int.tryParse(v);
        return (i != null && i < shared.length) ? shared[i] : null;
      case 'str':
        return v;
      case 'b':
        return v == '1';
      case 'e':
        return null;
      default:
        return num.tryParse(v) ?? v;
    }
  }
}

/// Converte o número de série de data do Excel (dias desde 30/12/1899).
DateTime excelSerialToDate(num serial) {
  final days = serial.floor();
  final base = DateTime.utc(1899, 12, 30).add(Duration(days: days));
  return DateTime(base.year, base.month, base.day);
}
