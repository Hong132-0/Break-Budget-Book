import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/services/auth_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/amount_field.dart';

/// 설정 탭 화면. 위에서부터 알바 시급 → 환산 단위(F7) → 게임(F8·F9 자리) → 계정(F1).
/// 시급·단위를 바꾸면 바로 저장되고, 홈과 즉시 환산 카드에도 바로 반영된다.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// 시급 줄을 누르면: 수정 창 → 저장하면 시급을 바꾼다.
  Future<void> _editWage(BuildContext context) async {
    final wage = await showDialog<int>(
      context: context,
      builder: (_) => _AmountDialog(
        title: '알바 시급 수정',
        label: '알바 시급',
        emptyMessage: '시급을 입력해 주세요',
        initial: settingsService.hourlyWage,
      ),
    );
    if (wage != null) settingsService.hourlyWage = wage; // 취소하면 null → 그대로
  }

  /// 단위 줄을 누르면: 가격 수정 창 → 저장하면 가격만 바꾼다.
  Future<void> _editPrice(BuildContext context, ConversionUnit unit) async {
    final price = await showDialog<int>(
      context: context,
      builder: (_) => _AmountDialog(
        title: '${unit.name} 가격 수정',
        label: '${unit.name} 1${unit.counter} 가격',
        emptyMessage: '가격을 입력해 주세요',
        initial: unit.price,
      ),
    );
    if (price != null) settingsService.updateUnitPrice(unit.id, price);
  }

  /// [단위 추가]를 누르면: 추가 창 → 저장하면 맨 뒤에 추가한다.
  Future<void> _addUnit(BuildContext context) async {
    final result = await showDialog<_NewUnit>(
      context: context,
      builder: (_) => const _AddUnitDialog(),
    );
    if (result != null) {
      settingsService.addUnit(
        name: result.name,
        counter: result.counter,
        price: result.price,
      );
    }
  }

  /// 휴지통을 누르면: 한 번 더 물어보고 삭제한다.
  Future<void> _deleteUnit(BuildContext context, ConversionUnit unit) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 단위를 삭제할까요?'),
        content: Text(unit.label),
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
    if (ok == true) settingsService.removeUnit(unit.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gray = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      // 시급·단위가 바뀌면 아래를 다시 그린다.
      body: ListenableBuilder(
        listenable: settingsService,
        builder: (context, _) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. 알바 시급
              const _SectionTitle('알바 시급'),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: const Text('시급'),
                trailing: Text(
                  formatWon(settingsService.hourlyWage),
                  style: theme.textTheme.titleMedium,
                ),
                onTap: () => _editWage(context),
              ),
              const Divider(),

              // 2. 환산 단위 (누르면 가격 수정, 휴지통은 삭제)
              const _SectionTitle('환산 단위'),
              if (settingsService.units.isEmpty)
                ListTile(title: Text('아직 환산 단위가 없어요', style: gray)),
              for (final unit in settingsService.units)
                ListTile(
                  leading: const Icon(Icons.swap_horiz),
                  title: Text(unit.label),
                  subtitle: Text(
                    unit.hobby == null
                        ? '직접 추가'
                        : '설문 추천 · ${unit.hobby!.label}',
                  ),
                  onTap: () => _editPrice(context, unit),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: '삭제',
                    onPressed: () => _deleteUnit(context, unit),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('단위 추가'),
                onTap: () => _addUnit(context),
              ),
              const Divider(),

              // 3. 게임 (F8 게임 재화, F9 과금 한도가 들어갈 자리)
              const _SectionTitle('게임'),
              ListTile(
                leading: const Icon(Icons.sports_esports),
                title: const Text('게임 재화 · 과금 한도'),
                subtitle: Text('준비 중', style: gray),
              ),
              const Divider(),

              // 4. 계정
              const _SectionTitle('계정'),
              ListTile(
                leading: const Icon(Icons.account_circle),
                title: const Text('로그인 계정'),
                subtitle: Text(authService.currentEmail ?? '-'),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('로그아웃'),
                // 로그아웃하면 AuthGate가 알아서 로그인 화면으로 바꿔 준다.
                onTap: () => authService.signOut(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 구역 제목 (예: "환산 단위")
class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

/// 금액 하나를 고치는 창 (시급, 단위 가격).
/// [저장]하면 새 금액을, [취소]하거나 창 밖을 누르면 null을 돌려준다.
class _AmountDialog extends StatefulWidget {
  const _AmountDialog({
    required this.title,
    required this.label,
    required this.emptyMessage,
    required this.initial,
  });

  final String title;
  final String label;
  final String emptyMessage;
  final int initial; // 처음 칸에 채워 둘 금액

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: widget.initial.toString(),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(int.parse(_controller.text));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: AmountField(
          controller: _controller,
          label: widget.label,
          validator: (value) =>
              validateWon(value, emptyMessage: widget.emptyMessage),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        TextButton(onPressed: _save, child: const Text('저장')),
      ],
    );
  }
}

/// 단위 추가 창에서 받은 값 (이름, 세는 말, 가격)
typedef _NewUnit = ({String name, String counter, int price});

/// 단위 추가 창. 이름·세는 말·가격을 받는다 (예: 커피 / 잔 / 4,500).
class _AddUnitDialog extends StatefulWidget {
  const _AddUnitDialog();

  @override
  State<_AddUnitDialog> createState() => _AddUnitDialogState();
}

class _AddUnitDialogState extends State<_AddUnitDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _counterController = TextEditingController();
  final _priceController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _counterController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final _NewUnit result = (
      name: _nameController.text.trim(),
      counter: _counterController.text.trim(),
      price: int.parse(_priceController.text),
    );
    Navigator.of(context).pop(result);
  }

  /// 글자 칸 검사: 비었으면(띄어쓰기만 있어도) [emptyMessage]
  String? _required(String? value, String emptyMessage) =>
      (value == null || value.trim().isEmpty) ? emptyMessage : null;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('단위 추가'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min, // 창 높이를 내용만큼만
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: '이름',
                  hintText: '예: 커피',
                  border: OutlineInputBorder(),
                ),
                inputFormatters: [LengthLimitingTextInputFormatter(10)],
                validator: (value) => _required(value, '이름을 입력해 주세요'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _counterController,
                decoration: const InputDecoration(
                  labelText: '세는 말',
                  hintText: '예: 잔',
                  border: OutlineInputBorder(),
                ),
                inputFormatters: [LengthLimitingTextInputFormatter(4)],
                validator: (value) => _required(value, '세는 말을 입력해 주세요'),
              ),
              const SizedBox(height: 12),
              AmountField(
                controller: _priceController,
                label: '가격 (1개당)',
                validator: (value) =>
                    validateWon(value, emptyMessage: '가격을 입력해 주세요'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        TextButton(onPressed: _save, child: const Text('저장')),
      ],
    );
  }
}
