import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 원 단위 숫자 입력 칸 (숫자만, 최대 9자리, 오른쪽에 "원").
/// 설문의 시급·가격 칸, 설정의 시급·단위 가격 칸, 게임 재화 개수 칸이 같이 쓴다.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.helperText,
    this.suffixText = '원',
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? helperText;
  final FormFieldValidator<String> validator;

  /// 칸 오른쪽에 붙는 글자. 기본은 "원", 게임 재화 개수 칸은 "개".
  final String suffixText;

  /// 글자가 바뀔 때마다 부를 함수 (안 줘도 됨)
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        suffixText: suffixText,
        border: const OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(9),
      ],
      validator: validator,
      onChanged: (_) => onChanged?.call(),
    );
  }
}

/// 원 단위 금액 칸 검사: 비었으면 [emptyMessage], 0이면 안내 문구, 괜찮으면 null.
String? validateWon(String? value, {required String emptyMessage}) {
  if (value == null || value.isEmpty) return emptyMessage;
  if (int.parse(value) == 0) return '0원보다 큰 금액을 입력해 주세요';
  return null; // null = 문제 없음
}
