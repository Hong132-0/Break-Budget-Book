import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:break_budget/models/app_theme.dart';
import 'package:break_budget/models/conversion_unit.dart';
import 'package:break_budget/models/expense.dart';
import 'package:break_budget/services/auth_service.dart';
import 'package:break_budget/services/settings_service.dart';
import 'package:break_budget/widgets/amount_field.dart';

/// 설정 탭 화면. 위에서부터 알바 시급 → 환산 단위(F7) → 게임(F8·F9) → 화면(테마 색·화면 모드) → 계정(F1).
/// 시급·단위를 바꾸면 바로 저장되고, 홈과 즉시 환산 카드에도 바로 반영된다.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  /// 테마 색 줄을 누르면: 색 선택 창. 색을 누르는 즉시 앱 전체 색이 바뀐다.
  Future<void> _pickThemeColor(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const _ThemeColorDialog(),
  );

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

  /// [게임 재화 추가]를 누르면: 추가 창 → 저장하면 게임 구역 맨 뒤에 추가한다 (F8).
  Future<void> _addGameCurrency(BuildContext context) async {
    final result = await showDialog<_GameRate>(
      context: context,
      builder: (_) => const _GameCurrencyDialog(),
    );
    if (result != null) {
      settingsService.addUnit(
        name: result.name,
        counter: '개',
        price: result.price,
        quantity: result.quantity,
        isGameCurrency: true,
      );
    }
  }

  /// 게임 재화 줄을 누르면: 환율 수정 창(이름은 그대로) → 저장하면 원·개수를 바꾼다 (F8).
  Future<void> _editGameRate(BuildContext context, ConversionUnit game) async {
    final result = await showDialog<_GameRate>(
      context: context,
      builder: (_) => _GameCurrencyDialog(editing: game),
    );
    if (result != null) {
      settingsService.updateUnitPrice(
        game.id,
        result.price,
        quantity: result.quantity,
      );
    }
  }

  /// 게임 과금 한도 줄을 누르면: 수정 창 → 저장하면 한도를 바꾸고, [한도 없애기]면 없앤다 (F9).
  Future<void> _editLimit(BuildContext context) async {
    final result = await showDialog<_LimitResult>(
      context: context,
      builder: (_) => _LimitDialog(initial: settingsService.gameMonthlyLimit),
    );
    // result가 null = 취소 → 그대로. result.limit가 null = 한도 없애기.
    if (result != null) settingsService.gameMonthlyLimit = result.limit;
  }

  /// 휴지통을 누르면: 한 번 더 물어보고 삭제한다.
  Future<void> _deleteUnit(BuildContext context, ConversionUnit unit) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(unit.isGameCurrency ? '이 게임 재화를 삭제할까요?' : '이 단위를 삭제할까요?'),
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
              if (settingsService.lifeUnits.isEmpty)
                ListTile(title: Text('아직 환산 단위가 없어요', style: gray)),
              for (final unit in settingsService.lifeUnits)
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

              // 3. 게임: 게임 재화(F8, 누르면 환율 수정) + 과금 한도(F9, 누르면 수정)
              const _SectionTitle('게임'),
              for (final game in settingsService.gameCurrencies)
                ListTile(
                  leading: const Icon(Icons.diamond_outlined),
                  title: Text(game.label),
                  subtitle: const Text('게임 재화'),
                  onTap: () => _editGameRate(context, game),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    tooltip: '삭제',
                    onPressed: () => _deleteUnit(context, game),
                  ),
                ),
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('게임 재화 추가'),
                onTap: () => _addGameCurrency(context),
              ),
              ListTile(
                leading: const Icon(Icons.sports_esports),
                title: const Text('게임 과금 한도'),
                trailing: Text(
                  settingsService.gameMonthlyLimit == null
                      ? '정하지 않음'
                      : '월 ${formatWon(settingsService.gameMonthlyLimit!)}',
                  style: theme.textTheme.titleMedium,
                ),
                onTap: () => _editLimit(context),
              ),
              const Divider(),

              // 4. 화면: 테마 색(누르면 선택 창) + 화면 모드(밝게·어둡게·시스템)
              const _SectionTitle('화면'),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: const Text('테마 색'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ColorDot(color: settingsService.themeColor.seed, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      settingsService.themeColor.label,
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                onTap: () => _pickThemeColor(context),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Row(
                  children: [
                    const Icon(Icons.brightness_6_outlined),
                    const SizedBox(width: 16),
                    const Expanded(child: Text('화면 모드')),
                    // 셋 중 하나만 고르는 버튼. 누르면 바로 바뀐다.
                    SegmentedButton<ThemeMode>(
                      segments: [
                        for (final mode in const [
                          ThemeMode.light,
                          ThemeMode.dark,
                          ThemeMode.system,
                        ])
                          ButtonSegment(
                            value: mode,
                            label: Text(themeModeLabel(mode)),
                          ),
                      ],
                      selected: {settingsService.themeMode},
                      showSelectedIcon: false,
                      onSelectionChanged: (selected) =>
                          settingsService.themeMode = selected.first,
                    ),
                  ],
                ),
              ),
              const Divider(),

              // 5. 계정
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

/// 게임 재화 창에서 받은 값: 이름, [price]원에 [quantity]개
typedef _GameRate = ({String name, int price, int quantity});

/// 게임 재화 추가·환율 수정 창 (F8). 게임 상점에 적힌 대로 "10,000원 = 1,380개"처럼 넣는다.
/// [editing]을 주면 환율 수정 창: 이름 칸 없이 원·개수만 고친다.
class _GameCurrencyDialog extends StatefulWidget {
  const _GameCurrencyDialog({this.editing});

  /// 환율을 고칠 게임 재화. null이면 새로 추가.
  final ConversionUnit? editing;

  @override
  State<_GameCurrencyDialog> createState() => _GameCurrencyDialogState();
}

class _GameCurrencyDialogState extends State<_GameCurrencyDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late final _priceController = TextEditingController(
    text: widget.editing?.price.toString() ?? '',
  );
  late final _quantityController = TextEditingController(
    text: widget.editing?.quantity.toString() ?? '',
  );

  bool get _isEdit => widget.editing != null;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final _GameRate result = (
      name: _isEdit ? widget.editing!.name : _nameController.text.trim(),
      price: int.parse(_priceController.text),
      quantity: int.parse(_quantityController.text),
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? '${widget.editing!.name} 환율 수정' : '게임 재화 추가'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min, // 창 높이를 내용만큼만
            children: [
              // 새로 추가할 때만 이름 칸
              if (!_isEdit) ...[
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: '이름',
                    hintText: '예: 롤 RP',
                    border: OutlineInputBorder(),
                  ),
                  inputFormatters: [LengthLimitingTextInputFormatter(10)],
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? '이름을 입력해 주세요'
                      : null,
                ),
                const SizedBox(height: 12),
              ],
              // 환율: [금액]원 = [받는 개수]개
              AmountField(
                controller: _priceController,
                label: '금액',
                helperText: '게임 상점에 적힌 대로 (예: 10,000원에 1,380개)',
                validator: (value) =>
                    validateWon(value, emptyMessage: '금액을 입력해 주세요'),
              ),
              const SizedBox(height: 12),
              AmountField(
                controller: _quantityController,
                label: '받는 개수',
                suffixText: '개',
                validator: (value) {
                  if (value == null || value.isEmpty) return '개수를 입력해 주세요';
                  if (int.parse(value) == 0) return '1개 이상 입력해 주세요';
                  return null;
                },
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

/// 한도 창의 결과. limit가 null이면 "한도 없애기"를 누른 것.
typedef _LimitResult = ({int? limit});

/// 게임 과금 월 한도 수정 창 (F9). [initial]이 있으면(한도를 정해 둔 상태) [한도 없애기] 버튼도 보여준다.
class _LimitDialog extends StatefulWidget {
  const _LimitDialog({required this.initial});

  /// 지금 한도. null이면 아직 안 정함.
  final int? initial;

  @override
  State<_LimitDialog> createState() => _LimitDialogState();
}

class _LimitDialogState extends State<_LimitDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _controller = TextEditingController(
    text: widget.initial?.toString() ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final _LimitResult result = (limit: int.parse(_controller.text));
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('게임 과금 한도'),
      content: Form(
        key: _formKey,
        child: AmountField(
          controller: _controller,
          label: '한 달 한도',
          helperText: '이번 달 게임 과금이 이 금액을 넘으면 알려 줘요',
          validator: (value) => validateWon(value, emptyMessage: '한도를 입력해 주세요'),
        ),
      ),
      actions: [
        // 한도를 정해 둔 상태에서만 "없애기"를 보여준다
        if (widget.initial != null)
          TextButton(
            onPressed: () {
              const _LimitResult result = (limit: null);
              Navigator.of(context).pop(result);
            },
            child: const Text('한도 없애기'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        TextButton(onPressed: _save, child: const Text('저장')),
      ],
    );
  }
}

/// 색 동그라미 하나. [selected]면 가운데에 체크 표시를 한다.
class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.size,
    this.selected = false,
  });

  final Color color;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: selected
          ? Icon(Icons.check, color: Colors.white, size: size * 0.6)
          : null,
    );
  }
}

/// 테마 색 선택 창. 색 8개 중 하나를 누르면 바로 저장되고 앱 전체 색이 바뀐다.
class _ThemeColorDialog extends StatelessWidget {
  const _ThemeColorDialog();

  @override
  Widget build(BuildContext context) {
    // 색을 누를 때마다 체크 표시가 옮겨 가도록 설정 저장소를 듣는다.
    return ListenableBuilder(
      listenable: settingsService,
      builder: (context, _) => AlertDialog(
        title: const Text('테마 색'),
        content: Wrap(
          spacing: 12,
          runSpacing: 16,
          children: [
            for (final color in AppThemeColor.values)
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => settingsService.themeColor = color,
                child: SizedBox(
                  width: 56,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _ColorDot(
                        color: color.seed,
                        size: 44,
                        selected: color == settingsService.themeColor,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        color.label,
                        style: Theme.of(context).textTheme.labelSmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('닫기'),
          ),
        ],
      ),
    );
  }
}
