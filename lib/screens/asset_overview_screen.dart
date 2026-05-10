import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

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
          
          // 円グラフセクション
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
          
          const SizedBox(height: 16),
          
          // 資産リストセクション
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