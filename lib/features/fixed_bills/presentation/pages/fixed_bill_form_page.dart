// lib/features/fixed_bills/presentation/pages/fixed_bill_form_page.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/financial_period.dart';
import '../../../../shared/providers/month_start_day_provider.dart';
import '../../../../core/utils/currency_input_formatter.dart';
import '../../../../shared/widgets/amount_field.dart';
import '../../../accounts/presentation/providers/account_providers.dart';
import '../../../categories/domain/entities/category.dart';
import '../../../categories/domain/entities/subcategory.dart';
import '../../../categories/presentation/providers/category_providers.dart';
import '../../../home/presentation/providers/dashboard_provider.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../domain/fixed_bill.dart';
import '../providers/fixed_bill_providers.dart';

/// Em quais meses a conta se repete.
enum _Repeat {
  monthly('Todo mês'),
  once('Só um mês'),
  range('De um mês até outro');

  const _Repeat(this.label);

  final String label;
}

/// Cadastro e edição de conta fixa.
class FixedBillFormPage extends ConsumerStatefulWidget {
  const FixedBillFormPage({super.key, this.bill});

  /// Quando não nulo, edita esta conta.
  final FixedBill? bill;

  @override
  ConsumerState<FixedBillFormPage> createState() => _FixedBillFormPageState();
}

class _FixedBillFormPageState extends ConsumerState<FixedBillFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _amount = TextEditingController();
  TransactionType _type = TransactionType.expense;
  int? _dueDay;
  String? _categoryId;
  String? _subcategoryId;
  String? _accountId;
  bool _active = true;
  _Repeat _repeat = _Repeat.monthly;
  DateTime? _startMonth;
  DateTime? _endMonth;
  BillPayment _payment = BillPayment.manual;
  bool _saving = false;

  bool get _isEdit => widget.bill != null;

  @override
  void initState() {
    super.initState();
    final b = widget.bill;
    if (b != null) {
      _name.text = b.name;
      _amount.text =
          CurrencyInputFormatter().formatValue(b.expectedAmount / 100);
      _type = b.type;
      _dueDay = b.dueDay;
      _categoryId = b.categoryId;
      _subcategoryId = b.subcategoryId;
      _accountId = b.accountId;
      _active = b.active;
      _startMonth = b.startMonth;
      _endMonth = b.endMonth;
      if (b.startMonth != null || b.endMonth != null) {
        _repeat = b.startMonth == b.endMonth ? _Repeat.once : _Repeat.range;
      }
      _payment = b.payment;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// Primeiro e último mês, conforme a repetição escolhida.
  (DateTime?, DateTime?) get _months => switch (_repeat) {
        _Repeat.monthly => (null, null),
        _Repeat.once => (_startMonth, _startMonth),
        _Repeat.range => (_startMonth, _endMonth),
      };

  void _setRepeat(_Repeat value) => setState(() {
        _repeat = value;
        if (value == _Repeat.once) {
          _startMonth ??= ref.read(selectedMonthProvider);
        }
      });

  /// Explica em que datas a conta vence com o que foi escolhido.
  String? _dueHint(int startDay) {
    final (start, end) = _months;
    if (start == null) return null;
    final day = _dueDay;
    if (day == null) {
      return 'Período de ${FinancialPeriod.rangeLabel(start, startDay)}.';
    }
    final probe = FixedBill(
      id: '',
      name: '',
      type: _type,
      expectedAmount: 0,
      dueDay: day,
    );
    String due(DateTime m) =>
        DateFormatter.shortDate(probe.dueDateIn(m, startDay)!);
    if (start == end) return 'Vence uma vez, em ${due(start)}.';
    if (end == null) return 'Primeiro vencimento em ${due(start)}.';
    if (end.isBefore(start)) return null;
    final count = (end.year - start.year) * 12 + end.month - start.month + 1;
    return 'Vence $count vezes, de ${due(start)} a ${due(end)}.';
  }

  static const _automaticHint =
      'No vencimento, o app lança o valor previsto como pago e desconta da '
      'conta bancária escolhida, ao ser aberto. Precisa de dia, valor e conta '
      'bancária.';

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final (start, end) = _months;
    if (start != null && end != null && end.isBefore(start)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('O mês final não pode ser antes do mês inicial.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    final bill = FixedBill(
      id: widget.bill?.id ?? '',
      name: _name.text.trim(),
      type: _type,
      expectedAmount:
          (CurrencyInputFormatter.extractValue(_amount.text) * 100).round(),
      dueDay: _dueDay,
      categoryId: _categoryId,
      subcategoryId: Subcategory.checked(_subcategoryId, _categoryId),
      accountId: _accountId,
      active: _active,
      startMonth: start,
      endMonth: end,
      payment: _type == TransactionType.income ? BillPayment.manual : _payment,
      autoFrom: widget.bill?.autoFrom,
    );
    try {
      await ref.read(fixedBillDataSourceProvider).save(bill);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar a conta.')),
      );
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir conta fixa?'),
        content: const Text(
          'Os lançamentos já feitos continuam no histórico.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    await ref.read(fixedBillDataSourceProvider).delete(widget.bill!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final categoryType = _type == TransactionType.income
        ? CategoryType.income
        : CategoryType.expense;
    // Arquivadas só aparecem se já eram as desta conta.
    final categories = [
      for (final c
          in ref.watch(watchCategoriesProvider(categoryType)).value ??
              const <Category>[])
        if (!c.isArchived || c.id == widget.bill?.categoryId) c,
    ];
    final subcategories = [
      for (final s in ref.watch(categoryLookupProvider).of(_categoryId))
        if (!s.isArchived || s.id == widget.bill?.subcategoryId) s,
    ];
    final subcategoryValue =
        subcategories.any((s) => s.id == _subcategoryId)
            ? _subcategoryId
            : null;
    final accounts = ref.watch(watchAccountsProvider).value ?? const [];
    final categoryValue =
        categories.any((c) => c.id == _categoryId) ? _categoryId : null;
    final accountValue =
        accounts.any((a) => a.id == _accountId) ? _accountId : null;

    final hint = _dueHint(ref.watch(monthStartDayProvider));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Editar conta fixa' : 'Nova conta fixa'),
        actions: [
          if (_isEdit)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Excluir',
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(
                  value: TransactionType.expense,
                  label: Text('Despesa'),
                  icon: Icon(Icons.arrow_upward_rounded),
                ),
                ButtonSegment(
                  value: TransactionType.income,
                  label: Text('Receita'),
                  icon: Icon(Icons.arrow_downward_rounded),
                ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _categoryId = null;
                _subcategoryId = null;
              }),
            ),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Ex.: Aluguel, Internet, Salário',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o nome' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AmountField(controller: _amount, label: 'Valor previsto por mês'),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int?>(
              initialValue: _dueDay,
              decoration: const InputDecoration(labelText: 'Dia do vencimento'),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Sem dia certo'),
                ),
                for (var d = 1; d <= 31; d++)
                  DropdownMenuItem<int?>(value: d, child: Text('Dia $d')),
              ],
              onChanged: (v) => setState(() => _dueDay = v),
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String?>(
              key: ValueKey('cat-${_type.name}'),
              initialValue: categoryValue,
              decoration: const InputDecoration(labelText: 'Categoria'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Nenhuma'),
                ),
                for (final c in categories)
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() {
                _categoryId = v;
                _subcategoryId = null;
              }),
            ),
            if (subcategories.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String?>(
                key: ValueKey('sub-$_categoryId'),
                initialValue: subcategoryValue,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Subcategoria'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Sem subcategoria'),
                  ),
                  for (final s in subcategories)
                    DropdownMenuItem<String?>(value: s.id, child: Text(s.name)),
                ],
                onChanged: (v) => setState(() => _subcategoryId = v),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String?>(
              initialValue: accountValue,
              decoration: const InputDecoration(
                labelText: 'Conta bancária sugerida',
              ),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('Escolher na hora'),
                ),
                for (final a in accounts)
                  DropdownMenuItem<String?>(value: a.id, child: Text(a.name)),
              ],
              onChanged: (v) => setState(() => _accountId = v),
            ),
            if (_type == TransactionType.expense) ...[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<BillPayment>(
                initialValue: _payment,
                decoration: InputDecoration(
                  labelText: 'Forma de pagamento',
                  helperText: _payment.isAutomatic ? _automaticHint : null,
                  helperMaxLines: 4,
                ),
                items: [
                  for (final p in BillPayment.values)
                    DropdownMenuItem(value: p, child: Text(p.label)),
                ],
                onChanged: (v) => setState(() => _payment = v ?? _payment),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<_Repeat>(
              initialValue: _repeat,
              decoration: const InputDecoration(labelText: 'Repetição'),
              items: [
                for (final r in _Repeat.values)
                  DropdownMenuItem(value: r, child: Text(r.label)),
              ],
              onChanged: (v) => _setRepeat(v ?? _repeat),
            ),
            if (_repeat == _Repeat.once) ...[
              const SizedBox(height: AppSpacing.md),
              _MonthField(
                label: 'Mês',
                value: _startMonth,
                onChanged: (v) => setState(() => _startMonth = v),
              ),
            ],
            if (_repeat == _Repeat.range) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _MonthField(
                      label: 'Começa em',
                      emptyText: 'Desde sempre',
                      value: _startMonth,
                      onChanged: (v) => setState(() => _startMonth = v),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _MonthField(
                      label: 'Termina em',
                      emptyText: 'Sem fim',
                      value: _endMonth,
                      onChanged: (v) => setState(() => _endMonth = v),
                    ),
                  ),
                ],
              ),
            ],
            if (hint != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Text(hint, style: Theme.of(context).textTheme.bodySmall),
              ),
            const SizedBox(height: AppSpacing.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ativa'),
              subtitle: const Text('Desligue para parar de prever esta conta'),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_isEdit ? 'Salvar' : 'Criar conta fixa'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Campo de mês/ano opcional que abre um seletor.
class _MonthField extends StatelessWidget {
  const _MonthField({
    required this.label,
    this.emptyText,
    required this.value,
    required this.onChanged,
  });

  final String label;

  /// Texto quando não há mês. Nulo: o mês é obrigatório.
  final String? emptyText;
  final DateTime? value;
  final ValueChanged<DateTime?> onChanged;

  Future<void> _pick(BuildContext context) async {
    final result = await showDialog<_MonthPick>(
      context: context,
      builder: (_) => _MonthPickerDialog(
        title: label,
        initial: value,
        canClear: emptyText != null,
      ),
    );
    if (result != null) onChanged(result.month);
  }

  @override
  Widget build(BuildContext context) {
    final v = value;
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_month_outlined),
        ),
        child: Text(
          v == null ? emptyText ?? '' : DateFormatter.monthYear(v),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// Resultado do seletor: [month] nulo significa "limpar".
class _MonthPick {
  const _MonthPick(this.month);
  final DateTime? month;
}

class _MonthPickerDialog extends StatefulWidget {
  const _MonthPickerDialog({
    required this.title,
    required this.canClear,
    this.initial,
  });

  final String title;
  final DateTime? initial;
  final bool canClear;

  @override
  State<_MonthPickerDialog> createState() => _MonthPickerDialogState();
}

class _MonthPickerDialogState extends State<_MonthPickerDialog> {
  static const _months = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho', //
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];

  late int _month;
  late int _year;

  @override
  void initState() {
    super.initState();
    final base = widget.initial ?? DateTime.now();
    _month = base.month;
    _year = base.year;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now().year;
    final firstYear = (_year < now - 5 ? _year : now - 5);
    final lastYear = (_year > now + 10 ? _year : now + 10);
    return AlertDialog(
      title: Text(widget.title),
      content: Row(
        children: [
          Expanded(
            flex: 3,
            child: DropdownButtonFormField<int>(
              initialValue: _month,
              decoration: const InputDecoration(labelText: 'Mês'),
              items: [
                for (var m = 1; m <= 12; m++)
                  DropdownMenuItem(value: m, child: Text(_months[m - 1])),
              ],
              onChanged: (v) => setState(() => _month = v ?? _month),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            flex: 2,
            child: DropdownButtonFormField<int>(
              initialValue: _year,
              decoration: const InputDecoration(labelText: 'Ano'),
              items: [
                for (var y = firstYear; y <= lastYear; y++)
                  DropdownMenuItem(value: y, child: Text('$y')),
              ],
              onChanged: (v) => setState(() => _year = v ?? _year),
            ),
          ),
        ],
      ),
      actions: [
        if (widget.canClear && widget.initial != null)
          TextButton(
            onPressed: () => Navigator.pop(context, const _MonthPick(null)),
            child: const Text('Limpar'),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        TextButton(
          onPressed: () =>
              Navigator.pop(context, _MonthPick(DateTime(_year, _month))),
          child: const Text('OK'),
        ),
      ],
    );
  }
}
