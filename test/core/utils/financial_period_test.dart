// test/core/utils/financial_period_test.dart

import 'package:controle_financeiro/core/utils/financial_period.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FinancialPeriod com dia 1 (mês de calendário)', () {
    test('janeiro vai de 01/01 a 31/01', () {
      final (start, end) = FinancialPeriod.range(DateTime(2027, 1), 1);
      expect(start, DateTime(2027, 1, 1));
      expect(end, DateTime(2027, 1, 31, 23, 59, 59));
    });

    test('monthOf devolve o próprio mês', () {
      expect(
          FinancialPeriod.monthOf(DateTime(2027, 3, 31), 1), DateTime(2027, 3));
    });
  });

  group('FinancialPeriod com dia 25 (planilha)', () {
    test('dezembro de 2026 vai de 25/12/2026 a 24/01/2027', () {
      final (start, end) = FinancialPeriod.range(DateTime(2026, 12), 25);
      expect(start, DateTime(2026, 12, 25));
      expect(end, DateTime(2027, 1, 24, 23, 59, 59));
      expect(
          FinancialPeriod.rangeLabel(DateTime(2026, 12), 25), '25/12 a 24/01');
    });

    test('10/01 cai no período de dezembro do ano anterior', () {
      expect(FinancialPeriod.monthOf(DateTime(2027, 1, 10), 25),
          DateTime(2026, 12));
    });

    test('25/01 já cai no período de janeiro', () {
      expect(FinancialPeriod.monthOf(DateTime(2027, 1, 25), 25),
          DateTime(2027, 1));
    });

    test('25/12 cai no período de dezembro', () {
      expect(FinancialPeriod.monthOf(DateTime(2026, 12, 25), 25),
          DateTime(2026, 12));
    });

    test('períodos consecutivos não se sobrepõem nem deixam buraco', () {
      final endJan = FinancialPeriod.end(DateTime(2027, 1), 25);
      final startFeb = FinancialPeriod.start(DateTime(2027, 2), 25);
      expect(startFeb.difference(endJan), const Duration(seconds: 1));
    });
  });

  test('dia acima de 28 é limitado a 28', () {
    expect(FinancialPeriod.start(DateTime(2027, 3), 31), DateTime(2027, 3, 28));
  });
}
