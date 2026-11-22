import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:break_budget/models/expense.dart';
import 'package:break_budget/services/expense_service.dart';

/// 입력(+) 탭 화면. 금액·카테고리·날짜·메모를 받아 지출을 저장한다(F3).
/// 즉시 환산 카드(F4)는 13주차에 금액 칸 아래에 넣는다.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key});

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

  /// 저장 버튼을 누르면: 검사 → 저장 → 안내 → 칸 비우기
  void _save() {
    final amountOk = _formKey.currentState!.validate();
    setState(() => _showCategoryError = _category == null);
    if (!amountOk || _category == null) return;

    final expense = Expense(
      amount: int.parse(_amountController.text),
      category: _category!,
      date: _date,
      memo: _memoController.text.trim(),
      createdAt: DateTime.now(),
    );
    expenseService.add(expense);

    FocusScope.of(context).unfocus(); // 키보드 내리기
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${expense.category.label} ${expense.amountText} 저장했어요'),
      ),
    );

    // 다음 입력을 위해 칸을 비운다 (날짜는 다시 오늘로)
    _amountController.clear();
    _memoController.clear();
    setState(() {
      _category = null;
      _date = _today();
    });
  }

  /// 2026-11-23 → "2026년 11월 23일"
  String _dateText(DateTime date) => '${date.year}년 ${date.month}월 ${date.day}일';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('지출 입력')),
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

            // 저장 버튼
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('저장'),
            ),
          ],
        ),
      ),
    );
  }
}
