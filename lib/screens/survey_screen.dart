import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:break_budget/models/conversion.dart';
import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/models/hobby.dart';
import 'package:break_budget/services/settings_service.dart';

/// 가입 설문 화면(F2). 회원가입 직후에 한 번만 나온다.
/// 좋아하는 것과 알바 시급을 받아 추천 환산 단위를 저장하고, 닫히면 하단 탭 화면(홈)이 보인다.
class SurveyScreen extends StatefulWidget {
  const SurveyScreen({super.key});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  final _formKey = GlobalKey<FormState>();

  // 시급 칸. 처음에는 기본값(2026년 최저시급)을 채워 둔다.
  final _wageController =
      TextEditingController(text: defaultHourlyWage.toString());

  // 가격을 따로 물어보는 취미(운동·옷·친구 만나기)마다 입력 칸 하나씩
  final _priceControllers = {
    for (final hobby in Hobby.values)
      if (hobby.priceQuestion != null) hobby: TextEditingController(),
  };

  // 고른 취미 (여러 개)
  final _selected = <Hobby>{};

  @override
  void dispose() {
    _wageController.dispose();
    for (final controller in _priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// 칸에 적힌 숫자. 비어 있으면 null.
  int? _number(TextEditingController controller) =>
      int.tryParse(controller.text);

  /// 지금 입력한 값으로 만든 추천 단위 목록 (아래 미리보기에 쓴다)
  List<ConversionUnit> get _previewUnits {
    final result = <ConversionUnit>[];
    for (final hobby in Hobby.values) {
      if (!_selected.contains(hobby)) continue;
      final controller = _priceControllers[hobby];
      final price = controller == null ? null : _number(controller);
      final unit = ConversionUnit.recommendedFor(hobby, price: price);
      if (unit != null) result.add(unit);
    }
    return result;
  }

  /// [시작하기]: 검사 → 저장 → 설문 닫기
  void _start() {
    if (!_formKey.currentState!.validate()) return;

    // 고른 취미 중 가격을 물어본 것만 {취미: 가격}으로 모은다.
    final prices = <Hobby, int>{};
    for (final hobby in _selected) {
      final controller = _priceControllers[hobby];
      if (controller != null) prices[hobby] = int.parse(controller.text);
    }

    settingsService.saveSurvey(
      hourlyWage: int.parse(_wageController.text),
      hobbies: _selected,
      prices: prices,
    );
    // 설문을 닫으면 아래에 있던 하단 탭 화면(홈)이 보인다.
    Navigator.of(context).pop();
  }

  /// 금액 칸 검사: 비었거나 0이면 안내 문구
  String? _validateAmount(String? value, String emptyMessage) {
    if (value == null || value.isEmpty) return emptyMessage;
    if (int.parse(value) == 0) return '0원보다 큰 금액을 입력해 주세요';
    return null; // null = 문제 없음
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gray = theme.textTheme.bodySmall
        ?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final wage = _number(_wageController);

    // PopScope(canPop: false): 휴대폰 뒤로 가기로 설문을 건너뛰지 못하게 막는다.
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('시작하기 전에'),
          automaticallyImplyLeading: false, // 왼쪽 위 뒤로 가기 화살표 숨기기
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. 좋아하는 것 고르기 (여러 개)
                  Text('좋아하는 것을 골라 주세요', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text('여러 개 골라도 되고, 안 골라도 돼요', style: gray),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final hobby in Hobby.values)
                        FilterChip(
                          label: Text(hobby.label),
                          selected: _selected.contains(hobby),
                          // 누를 때마다 골랐다(on) ↔ 안 골랐다를 바꾼다.
                          onSelected: (on) => setState(() {
                            if (on) {
                              _selected.add(hobby);
                            } else {
                              _selected.remove(hobby);
                            }
                          }),
                        ),
                    ],
                  ),

                  // 2. 고른 것 중 가격을 물어보는 취미마다 입력 칸
                  for (final hobby in Hobby.values)
                    if (_selected.contains(hobby) && hobby.priceQuestion != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: _AmountField(
                          controller: _priceControllers[hobby]!,
                          label: hobby.priceQuestion!,
                          validator: (value) =>
                              _validateAmount(value, '금액을 입력해 주세요'),
                          onChanged: () => setState(() {}), // 미리보기 다시 그리기
                        ),
                      ),
                  const SizedBox(height: 32),

                  // 3. 알바 시급
                  _AmountField(
                    controller: _wageController,
                    label: '알바 시급',
                    helperText: '처음 값은 2026년 최저시급이에요',
                    validator: (value) =>
                        _validateAmount(value, '시급을 입력해 주세요'),
                    onChanged: () => setState(() {}),
                  ),
                  const SizedBox(height: 32),

                  // 4. 추천 환산 단위 미리보기
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('이렇게 바꿔서 보여드려요',
                              style: theme.textTheme.titleSmall),
                          const SizedBox(height: 8),
                          if (wage != null && wage > 0)
                            Text('· 알바 1시간 ${formatWon(wage)}'),
                          for (final unit in _previewUnits)
                            Text('· ${unit.label}'),
                          if (_selected.contains(Hobby.game)) ...[
                            const SizedBox(height: 8),
                            Text('게임 재화 환율은 나중에 설정에서 넣을 수 있어요',
                                style: gray),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  FilledButton(
                    onPressed: _start,
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('시작하기'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 원 단위 숫자 입력 칸 (숫자만, 최대 9자리). 시급·가격 칸이 같이 쓴다.
class _AmountField extends StatelessWidget {
  const _AmountField({
    required this.controller,
    required this.label,
    required this.validator,
    required this.onChanged,
    this.helperText,
  });

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final FormFieldValidator<String> validator;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        suffixText: '원',
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      validator: validator,
      onChanged: (_) => onChanged(),
    );
  }
}
