import 'package:flutter/material.dart';
import 'screens/asset_overview_screen.dart';
import 'screens/input_screen.dart';
import 'screens/calendar_screen.dart';

class MainContainer extends StatefulWidget {
  const MainContainer({super.key});

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  int _selectedIndex = 1; // 初期タブをカレンダーに設定

  final List<Widget> _screens = [
    const InputScreen(),                // 0: 入力
    const CalendarScreen(),             // 1: カレンダー
    const AssetOverviewScreen(),        // 2: グラフ (総資産画面を代用)
    const Center(child: Text('設定')),  // 3: 設定 (プレースホルダー)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.black45,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.edit_note), label: '入力'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month), label: 'カレンダー'),
          BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'グラフ'),
          BottomNavigationBarItem(icon: Icon(Icons.settings), label: '設定'),
        ],
      ),
    );
  }
}