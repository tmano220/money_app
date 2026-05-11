import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class AssetOverviewScreen extends StatelessWidget {
  const AssetOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    double bankSum = (appState.rakutenBank + appState.shimaneBank + appState.aozoraBank).toDouble();
    double paySum = (appState.rakutenPay + appState.payPay + appState.pasmo).toDouble();
    double cardSum = (appState.rakutenCard + appState.eposCard + appState.amazonCard).toDouble();
    double otherSum = (appState.investBalance + appState.pointBalance).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: const Text('資産内訳'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 24),
          const Text('現在の総資産', style: TextStyle(fontSize: 14, color: Colors.grey)),
          Text('¥ ${appState.totalBalance}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          
          SizedBox(
            height: 200,
            child: appState.totalBalance != 0 
              ? PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 40,
                    sections: [
                      if (bankSum != 0) PieChartSectionData(color: Colors.blue, value: bankSum.abs(), title: '銀行', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontSize: 10)),
                      if (paySum != 0) PieChartSectionData(color: Colors.orange, value: paySum.abs(), title: 'ペイ', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontSize: 10)),
                      if (cardSum != 0) PieChartSectionData(color: Colors.purple, value: cardSum.abs(), title: 'カード', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontSize: 10)),
                      if (otherSum != 0) PieChartSectionData(color: Colors.green, value: otherSum.abs(), title: '他', radius: 50, titleStyle: const TextStyle(color: Colors.white, fontSize: 10)),
                    ],
                  ),
                )
              : const Center(child: Text('データがありません', style: TextStyle(color: Colors.grey))),
          ),
          
          Expanded(
            child: ListView(
              children: [
                _buildSectionHeader('銀行口座'),
                _buildAssetTile(Icons.account_balance, '楽天銀行', appState.rakutenBank, Colors.blue),
                _buildAssetTile(Icons.account_balance, 'しまね銀行', appState.shimaneBank, Colors.blue),
                _buildAssetTile(Icons.account_balance, 'あおぞら銀行', appState.aozoraBank, Colors.blue),
                
                _buildSectionHeader('キャッシュレス・カード'),
                _buildAssetTile(Icons.qr_code, '楽天ペイ', appState.rakutenPay, Colors.orange),
                _buildAssetTile(Icons.qr_code, 'paypay', appState.payPay, Colors.orange),
                _buildAssetTile(Icons.directions_subway, 'pasmo', appState.pasmo, Colors.pinkAccent),
                _buildAssetTile(Icons.credit_card, '楽天カード', appState.rakutenCard, Colors.purple),
                _buildAssetTile(Icons.credit_card, 'eposカード', appState.eposCard, Colors.purple),
                _buildAssetTile(Icons.credit_card, 'amazonカード', appState.amazonCard, Colors.purple),
                
                _buildSectionHeader('投資・ポイント'),
                _buildAssetTile(Icons.trending_up, '投資信託', appState.investBalance, Colors.redAccent),
                _buildAssetTile(Icons.stars, 'ポイント', appState.pointBalance, Colors.green),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.grey.withOpacity(0.1),
      child: Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
    );
  }

  Widget _buildAssetTile(IconData icon, String name, int balance, Color color) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(name),
      trailing: Text('¥ $balance', style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}