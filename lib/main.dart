import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const MoneyApp());
}

class MoneyApp extends StatelessWidget {
  const MoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Money App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainContainer(), // ここを新しいコンテナに変更
      debugShowCheckedModeBanner: false,
    );
  }
}

// 1. タブの状態を管理するウィジェット
class MainContainer extends StatefulWidget {
  const MainContainer({super.key});

  @override
  State<MainContainer> createState() => _MainContainerState();
}

class _MainContainerState extends State<MainContainer> {
  // 現在選択されているタブの番号
  int _selectedIndex = 0;

  // 表示する画面のリスト
  static const List<Widget> _screens = [
    AssetOverviewScreen(), // 総資産画面
    Center(child: Text('入力を実装予定')), // 入力画面（仮）
    Center(child: Text('履歴を実装予定')), // 履歴画面（仮）
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      // 2. ボトムナビゲーションバーの実装
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index; // タップされた番号に更新
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'ホーム'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: '入力'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: '履歴'),
        ],
      ),
    );
  }
}

// 3. 総資産画面（元のHomeScreenの内容）
class AssetOverviewScreen extends StatelessWidget {
  const AssetOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('総資産'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 32),
          const Text('現在の総資産', style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 8),
          const Text('¥ 2,450,000', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
          const SizedBox(height: 32),
          SizedBox(
            height: 250,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                sections: [
                  PieChartSectionData(color: Colors.blue, value: 40, title: '預金', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(color: Colors.redAccent, value: 45, title: '投資信託', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  PieChartSectionData(color: Colors.orange, value: 15, title: 'ポイント', radius: 60, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          Expanded(
            child: ListView(
              children: const [
                ListTile(
                  leading: Icon(Icons.account_balance, color: Colors.blue),
                  title: Text('楽天銀行 (マネーブリッジ)'),
                  trailing: Text('¥ 1,000,000'),
                ),
                ListTile(
                  leading: Icon(Icons.trending_up, color: Colors.redAccent),
                  title: Text('eMAXIS Slim 全世界株式 (NISA)'),
                  trailing: Text('¥ 1,200,000'),
                ),
                ListTile(
                  leading: Icon(Icons.stars, color: Colors.orange),
                  title: Text('楽天ポイント'),
                  trailing: Text('250,000 pt'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}