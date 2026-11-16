import 'package:flutter/material.dart';

import 'package:break_budget/screens/add_expense_screen.dart';
import 'package:break_budget/screens/history_screen.dart';
import 'package:break_budget/screens/home_screen.dart';
import 'package:break_budget/screens/report_screen.dart';
import 'package:break_budget/screens/settings_screen.dart';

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
      // IndexedStack: 선택된 화면 하나만 보여주고, 나머지 화면의 상태(입력 중인 값 등)는 유지한다.
      body: IndexedStack(index: _selectedIndex, children: _screens),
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
