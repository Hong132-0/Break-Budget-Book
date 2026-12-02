import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/widgets/conversion_card.dart';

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

  static DateTime _today() => DateUtils.dateOnly(DateTime.now());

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
      amount: int.parse(_amountController.text),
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

    // 새 입력: 저장하고, 다음 입력을 위해 칸을 비운다 (날짜는 다시 오늘로)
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
  String _dateText(DateTime date) => '${date.year}년 ${date.month}월 ${date.day}일';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // 지금 금액 칸에 적힌 숫자 (비었으면 0)
    final amount = int.tryParse(_amountController.text) ?? 0;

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
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // 1. 금액 (숫자만, 최대 9자리)
            TextFormField(
              controller: _amountController,
              decoration: const InputDecoration(
                labelText: '금액',
                suffixText: '원',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(9),
              ],
              validator: (value) {
                if (value == null || value.isEmpty) return '금액을 입력해 주세요';
                if (int.parse(value) == 0) return '0원보다 큰 금액을 입력해 주세요';
                return null; // null = 문제 없음
              },
              // 숫자를 칠 때마다 화면을 다시 그려서 아래 환산 카드를 바로 바꾼다.
              onChanged: (_) => setState(() {}),
            ),

            // 1-1. 즉시 환산 카드 (F4). 금액이 비었거나 0이면 숨긴다.
            if (amount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: ConversionCard(amount: amount),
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
    );
  }
}
