import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class AssetOverviewScreen extends StatelessWidget {
  const AssetOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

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
          Text('¥ ${appState.totalBalance.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}', 
               style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(color: Colors.blue, value: appState.bankBalance.toDouble(), title: '預金', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  PieChartSectionData(color: Colors.redAccent, value: appState.investBalance.toDouble(), title: '投資', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                  PieChartSectionData(color: Colors.orange, value: appState.pointBalance.toDouble(), title: 'pt', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.account_balance, color: Colors.blue),
                  title: const Text('楽天銀行 (マネーブリッジ等)'),
                  trailing: Text('¥ ${appState.bankBalance}'),
                ),
                ListTile(
                  leading: const Icon(Icons.trending_up, color: Colors.redAccent),
                  title: const Text('eMAXIS Slim 全世界株式 (NISA)'),
                  trailing: Text('¥ ${appState.investBalance}'),
                ),
                ListTile(
                  leading: const Icon(Icons.stars, color: Colors.orange),
                  title: const Text('楽天ポイント'),
                  trailing: Text('${appState.pointBalance} pt'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}