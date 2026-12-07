import 'package:flutter/material.dart';

import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/screens/history_screen.dart';
import 'package:break_budget/screens/home_screen.dart';
import 'package:break_budget/screens/report_screen.dart';
import 'package:break_budget/screens/settings_screen.dart';
import 'package:break_budget/services/expense_service.dart';
import 'package:break_budget/services/settings_service.dart';

/// 하단 탭 5개를 보여주고, 누른 탭에 맞는 화면으로 바꿔 주는 틀 화면.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  // 지금 선택된 탭 번호 (0: 홈, 1: 내역, 2: 입력(+), 3: 리포트, 4: 설정)
  int _selectedIndex = 0;

  // 탭 순서대로 보여줄 화면 목록
  static const List<Widget> _screens = [
    HomeScreen(),
    HistoryScreen(),
    AddExpenseScreen(),
    ReportScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // IndexedStack: 선택된 화면 하나만 보여주고, 나머지 화면의 상태(입력 중인 값 등)는 유지한다.
          IndexedStack(index: _selectedIndex, children: _screens),

          // 로그인 직후 Firestore에서 데이터를 받아 오는 1~2초 동안은 화면을 덮고 로딩 표시를 보여준다.
          // (덮지 않으면 그동안 홈이 "0원"으로 보인다)
          ListenableBuilder(
            listenable: Listenable.merge([expenseService, settingsService]),
            builder: (context, _) {
              final loading =
                  expenseService.isLoading || settingsService.isLoading;
              if (!loading) return const SizedBox.shrink();
              return const _LoadingCover();
            },
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        // 탭을 누르면 번호를 바꾸고 화면을 다시 그린다.
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: '홈',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: '내역',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: '입력',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: '리포트',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '설정',
          ),
        ],
      ),
    );
  }
}

/// 데이터를 불러오는 동안 탭 화면 전체를 덮는 로딩 표시.
class _LoadingCover extends StatelessWidget {
  const _LoadingCover();

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      // 바탕색으로 덮어서 아래의 "0원" 화면이 비치지 않게 한다
      child: ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('불러오는 중…'),
            ],
          ),
        ),
      ),
    );
  }
}
