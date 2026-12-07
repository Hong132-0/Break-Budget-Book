import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/conversion_summary.dart';
import 'package:break_budget/widgets/receipt_card.dart';

/// 지출 입력 화면(F3). 금액·카테고리·날짜·메모를 받아 지출을 저장한다.
/// [expense]를 넘기면 "수정 화면"이 된다(F5 내역에서 한 줄을 눌렀을 때). 수정 화면에서는 삭제도 할 수 있다.
/// 금액 칸 아래에는 즉시 환산 카드(F4)가 나온다.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, this.expense});

  /// 수정할 지출. null이면 새로 입력.
  final Expense? expense;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  // 폼 전체를 한 번에 검사(validate)하기 위한 열쇠
  final _formKey = GlobalKey<FormState>();

  // 글자 입력 칸의 내용을 읽고 지우기 위한 컨트롤러
  final _amountController = TextEditingController();
  final _memoController = TextEditingController();

  ExpenseCategory? _category; // 아직 안 골랐으면 null
  bool _showCategoryError = false; // "카테고리를 골라 주세요" 표시 여부
  DateTime _date = _today(); // 기본값은 오늘
  _AmountUnit _unit = _AmountUnit.won; // 금액 단위 버튼. 항상 [원]으로 시작

  static DateTime _today() => DateUtils.dateOnly(DateTime.now());

  /// 실제 금액(원) = 금액 칸의 숫자 × 고른 단위. 소수점도 된다.
  /// 예: 5 + [만] → 50,000, 5.5 + [만] → 55,000
  /// 칸이 비었거나, 1원 아래로 떨어지면(예: 12.5 + [원] = 12.5원) null.
  int? get _exactAmount {
    final text = _amountController.text;
    // 점을 뺀 숫자. 예: "5.5" → 55 (점만 있거나 비었으면 계산할 수 없음)
    final digits = int.tryParse(text.replaceAll('.', ''));
    if (digits == null) return null;

    // 소수점 아래 자릿수만큼 10을 곱한 수. 예: "5.5" → 1자리 → 10, "5" → 0자리 → 1
    final decimalPlaces = text.contains('.') ? text.split('.')[1].length : 0;
    var divisor = 1;
    for (var i = 0; i < decimalPlaces; i++) {
      divisor *= 10;
    }

    // 예: 5.5 + [만] → 55 × 10,000 ÷ 10 = 55,000
    // (소수를 직접 곱하면 컴퓨터 계산 오차가 생길 수 있어서, 정수로만 계산한다)
    final total = digits * _unit.value;
    if (total % divisor != 0) return null; // 나누어떨어지지 않음 = 1원 아래로 떨어짐
    return total ~/ divisor;
  }

  /// 화면에 쓰는 실제 금액. 계산할 수 없으면 0 (이때 환산 카드는 숨겨진다).
  int get _amount => _exactAmount ?? 0;

  /// 이번 지출까지 더하면 게임 과금 월 한도를 얼마나 넘는지 (F9). 안 넘거나 상관없으면 0.
  /// 지출 날짜가 속한 달 기준이고, 수정 중이면 원래 지출은 빼고 계산한다 (두 번 더하지 않게).
  int get _gameOverLimit {
    final limit = settingsService.gameMonthlyLimit;
    if (_category != ExpenseCategory.game || limit == null || _amount <= 0) {
      return 0;
    }
    final spent = expenseService
        .monthly(_date, category: ExpenseCategory.game)
        .where((e) => e.id != widget.expense?.id)
        .fold(0, (sum, e) => sum + e.amount);
    final over = spent + _amount - limit;
    return over > 0 ? over : 0;
  }

  /// 저장할 수 있는 가장 큰 금액 (9자리)
  static const int _maxAmount = 999999999;

  /// 수정 화면인지 (수정할 지출을 받았는지)
  bool get _isEdit => widget.expense != null;

  @override
  void initState() {
    super.initState();
    // 수정 화면이면 원래 내용을 칸에 채워 둔다.
    final old = widget.expense;
    if (old != null) {
      _amountController.text = old.amount.toString();
      _memoController.text = old.memo;
      _category = old.category;
      _date = old.date;
    }
  }

  @override
  void dispose() {
    // 화면이 없어질 때 컨트롤러도 정리한다.
    _amountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  /// 날짜 칸을 누르면 달력을 띄우고, 고른 날짜로 바꾼다.
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: _today(), // 미래 날짜는 못 고르게
    );
    if (picked != null) {
      setState(() => _date = picked);
    }
  }

  /// 저장 버튼을 누르면: 검사 → 저장(또는 수정) → 안내
  void _save() {
    final amountOk = _formKey.currentState!.validate();
    setState(() => _showCategoryError = _category == null);
    if (!amountOk || _category == null) return;

    final old = widget.expense;
    final expense = Expense(
      // 수정이면 원래 id·입력 시각을 그대로, 새 입력이면 지금 시각으로 새 id를 만든다.
      id: old?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
      createdAt: old?.createdAt ?? DateTime.now(),
      amount: _amount, // 단위를 곱한 실제 금액(원)으로 저장
      category: _category!,
      date: _date,
      memo: _memoController.text.trim(),
    );

    FocusScope.of(context).unfocus(); // 키보드 내리기
    final messenger = ScaffoldMessenger.of(context);

    if (_isEdit) {
      // 수정: 바꾸고 내역 화면으로 돌아간다.
      expenseService.update(expense);
      messenger.showSnackBar(const SnackBar(content: Text('수정했어요')));
      Navigator.of(context).pop();
      return;
    }

    // 새 입력: 저장하고, 다음 입력을 위해 칸을 비운다 (날짜는 다시 오늘로, 단위는 다시 [원]으로)
    expenseService.add(expense);
    messenger.showSnackBar(
      SnackBar(
        content: Text('${expense.category.label} ${expense.amountText} 저장했어요'),
      ),
    );
    _amountController.clear();
    _memoController.clear();
    setState(() {
      _category = null;
      _date = _today();
      _unit = _AmountUnit.won;
    });
  }

  /// 수정 화면의 휴지통 버튼: 한 번 더 물어보고 삭제한다.
  Future<void> _delete() async {
    final old = widget.expense!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 지출을 삭제할까요?'),
        content: Text('${old.category.label} ${old.amountText}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    // "삭제"를 안 눌렀거나, 그사이 화면이 닫혔으면 아무것도 안 함
    if (ok != true || !mounted) return;

    expenseService.remove(old.id);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('삭제했어요')));
    Navigator.of(context).pop();
  }

  /// 2026-11-23 → "2026년 11월 23일"
  String _dateText(DateTime date) =>
      '${date.year}년 ${date.month}월 ${date.day}일';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = _amount; // 단위를 곱한 실제 금액 (비었으면 0)

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? '지출 수정' : '지출 입력'),
        actions: [
          // 수정 화면에서만 휴지통 버튼을 보여준다.
          if (_isEdit)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline),
              tooltip: '삭제',
            ),
        ],
      ),
      // SingleChildScrollView + Column: 칸이 몇 개 안 되니 한 번에 다 그린다.
      // (ListView는 화면 밖 칸을 안 그려서, 저장할 때 검사에서 빠질 수 있다)
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. 금액 (숫자와 점 하나, 최대 9글자). 칸 오른쪽에 고른 단위를 보여준다 (예: "만원")
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: '금액',
                  suffixText: _unit.suffix,
                  // 단위가 [원]이 아니면 칸 아래에 실제 금액을 보여준다 (예: "= 50,000원")
                  helperText: _unit != _AmountUnit.won && amount > 0
                      ? '= ${formatWon(amount)}'
                      : null,
                  border: const OutlineInputBorder(),
                ),
                // decimal: true → 키보드에 점(.) 키가 나온다
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  // 맨 앞부터 "숫자 + 점 한 개 + 숫자" 모양까지만 받는다 (점을 두 번 치면 무시)
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                  LengthLimitingTextInputFormatter(9),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty || value == '.') {
                    return '금액을 입력해 주세요';
                  }
                  final amount = _exactAmount;
                  if (amount == null) return '1원 단위까지만 입력할 수 있어요';
                  if (amount == 0) return '0원보다 큰 금액을 입력해 주세요';
                  if (amount > _maxAmount) return '금액이 너무 커요';
                  return null; // null = 문제 없음
                },
                // 숫자를 칠 때마다 화면을 다시 그려서 아래 환산 카드를 바로 바꾼다.
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 8),

              // 1-1. 금액 단위 버튼 (큰 단위부터, 하나만 선택)
              SegmentedButton<_AmountUnit>(
                segments: [
                  for (final unit in _AmountUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.label)),
                ],
                selected: {_unit},
                showSelectedIcon: false, // 고른 버튼 앞에 체크 표시를 안 붙인다 (자리가 좁아서)
                onSelectionChanged: (selected) =>
                    setState(() => _unit = selected.first),
              ),

              // 1-2. 즉시 환산 카드 (F4). 금액이 비었거나 0이면 숨긴다.
              if (amount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: ReceiptCard(amount: amount),
                ),
              const SizedBox(height: 24),

              // 2. 카테고리 (6개 중 하나)
              Text('카테고리', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in ExpenseCategory.values)
                    ChoiceChip(
                      label: Text(category.label),
                      selected: _category == category,
                      onSelected: (_) => setState(() {
                        _category = category;
                        _showCategoryError = false;
                      }),
                    ),
                ],
              ),
              if (_showCategoryError)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    '카테고리를 골라 주세요',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),

              // 2-1. 게임 과금 한도 경고 (F9). 저장은 막지 않고 보여주기만 한다.
              // 한도·지출 목록이 다른 탭에서 바뀌어도 바로 다시 계산되게 둘 다 듣는다.
              ListenableBuilder(
                listenable: Listenable.merge([settingsService, expenseService]),
                builder: (context, _) {
                  final over = _gameOverLimit;
                  // 안 넘으면 아무것도 안 보임
                  if (over == 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _LimitWarningCard(over: over),
                  );
                },
              ),
              const SizedBox(height: 24),

              // 3. 날짜 (누르면 달력)
              Text('날짜', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(_dateText(_date)),
              ),
              const SizedBox(height: 24),

              // 4. 메모 (안 써도 됨)
              TextFormField(
                controller: _memoController,
                decoration: const InputDecoration(
                  labelText: '메모 (선택)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),

              // 저장 버튼 (수정 화면이면 "수정 완료")
              FilledButton(
                onPressed: _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(_isEdit ? '수정 완료' : '저장'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 게임 과금 한도 초과 경고 카드 (F9). 넘는 금액과 그 금액의 환산(알바 시간 + 생활 단위)을 보여준다.
class _LimitWarningCard extends StatelessWidget {
  const _LimitWarningCard({required this.over});

  /// 한도를 넘는 금액 (원)
  final int over;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textColor = colors.onErrorContainer;

    return Card(
      color: colors.errorContainer, // 빨간 계열 배경
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: textColor),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '이번 달 게임 과금 한도를 ${formatWon(over)} 넘어요',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // 항목 단위로 줄바꿈되는 환산 줄 (단어 중간에서 끊기지 않게)
            ConversionSummary(
              prefix: '넘는 ${formatWon(over)}이면',
              amount: over,
              style: theme.textTheme.bodyMedium?.copyWith(color: textColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// 금액 단위 버튼 (PRD "금액 단위 버튼 (F3)"). 큰 단위부터 순서대로.
/// 실제 금액 = 금액 칸의 숫자 × [value]. 예: 5 + [만] → 50,000원
enum _AmountUnit {
  million('백만', 1000000),
  hundredThousand('십만', 100000),
  tenThousand('만', 10000),
  thousand('천', 1000),
  won('원', 1);

  const _AmountUnit(this.label, this.value);

  /// 버튼에 보여줄 글자
  final String label;

  /// 이 단위가 몇 원인지
  final int value;

  /// 금액 칸 오른쪽에 붙일 글자. 예: [만] → "만원", [원] → "원"
  String get suffix => this == won ? '원' : '$label원';
}
