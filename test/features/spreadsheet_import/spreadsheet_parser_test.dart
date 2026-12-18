import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:controle_financeiro/core/utils/xlsx_reader.dart';
import 'package:controle_financeiro/features/spreadsheet_import/domain/spreadsheet_parser.dart';
import 'package:controle_financeiro/features/transactions/domain/entities/transaction.dart';
import 'package:flutter_test/flutter_test.dart';

/// Monta um .xlsx mínimo com uma aba, células em texto compartilhado,
/// texto de fórmula e números.
List<int> _buildXlsx() {
  final files = <String, String>{
    'xl/workbook.xml': '''<?xml version="1.0" encoding="UTF-8"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"
 xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
 <sheets><sheet name="Contas" sheetId="1" r:id="rId1"/></sheets></workbook>''',
    'xl/_rels/workbook.xml.rels': '''<?xml version="1.0" encoding="UTF-8"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
 <Relationship Id="rId1" Type="worksheet" Target="worksheets/sheet1.xml"/>
</Relationships>''',
    'xl/sharedStrings.xml': '''<?xml version="1.0" encoding="UTF-8"?>
<sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
 <si><t>Conta</t></si><si><t>Água</t></si><si><r><t>Sa</t></r><r><t>ída</t></r></si>
</sst>''',
    'xl/worksheets/sheet1.xml': '''<?xml version="1.0" encoding="UTF-8"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>
 <row r="1"><c r="A1" t="s"><v>0</v></c></row>
 <row r="3"><c r="A3" t="s"><v>1</v></c><c r="B3" t="s"><v>2</v></c>
  <c r="D3"><v>300.5</v></c><c r="E3" t="str"><f>A3</f><v>Água</v></c></row>
</sheetData></worksheet>''',
  };
  final archive = Archive();
  files.forEach((name, content) {
    archive.add(ArchiveFile.bytes(name, utf8.encode(content)));
  });
  return ZipEncoder().encode(archive);
}

void main() {
  group('XlsxReader', () {
    test('lê textos, números, fórmulas e respeita linhas e colunas vazias', () {
      final sheets = XlsxReader.read(_buildXlsx());
      final rows = sheets['Contas']!;
      expect(rows[0], ['Conta']);
      expect(rows[1], isEmpty);
      expect(rows[2], ['Água', 'Saída', null, 300.5, 'Água']);
    });

    test('converte número de série de data do Excel', () {
      expect(excelSerialToDate(46388), DateTime(2027, 1, 1));
    });
  });

  group('SpreadsheetParser', () {
    Map<String, List<List<Object?>>> sheets() => {
          'Contas': [
            ['Contas cadastradas'],
            ['Conta', 'Tipo', 'Categoria', 'Valor base'],
            ['Salário', 'Entrada', 'Salário', null],
            ['Luz', 'Saída', 'Moradia', 1100],
            ['Internet', 'Saída', 'Moradia', '129,90'],
            ['luz', 'Saída', 'Moradia', 1], // repetida: ignorada
            [null, null, null, null],
          ],
          'Lançamentos': [
            ['Lançamentos'],
            [
              'Data',
              'Conta',
              'Valor',
              'Tipo',
              'Categoria',
              'Período',
              'Observação'
            ],
            [46397, 'Luz', 1080, 'Saída', 'Moradia', 'x', 'conta de janeiro'],
            ['25/12/2026', 'salário', '8.000,00'],
            [46397, 'Desconhecida', 10],
            [null, 'Luz', 10],
            [null, null, null, '', ''],
          ],
        };

    test('lê as contas com tipo, categoria e valor base', () {
      final data = SpreadsheetParser.parse(sheets());
      expect(data.bills.map((b) => b.name), ['Salário', 'Luz', 'Internet']);
      expect(data.bills[0].type, TransactionType.income);
      expect(data.bills[0].expectedAmount, 0);
      expect(data.bills[1].type, TransactionType.expense);
      expect(data.bills[1].expectedAmount, 110000);
      expect(data.bills[2].expectedAmount, 12990);
      expect(data.bills[1].categoryName, 'Moradia');
    });

    test('lê lançamentos válidos e conta as linhas ignoradas', () {
      final data = SpreadsheetParser.parse(sheets());
      expect(data.entries, hasLength(2));
      expect(data.entries[0].date, DateTime(2027, 1, 10));
      expect(data.entries[0].billName, 'Luz');
      expect(data.entries[0].amount, 108000);
      expect(data.entries[0].note, 'conta de janeiro');
      expect(data.entries[1].billName, 'Salário');
      expect(data.entries[1].date, DateTime(2026, 12, 25));
      expect(data.entries[1].amount, 800000);
      expect(data.skippedRows, 2);
    });

    test('sem aba Contas dá erro claro', () {
      expect(
        () => SpreadsheetParser.parse({'Outra': const []}),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
