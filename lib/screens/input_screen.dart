import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http; // ★ 追加
import 'dart:convert'; // ★ 追加
import '../app_state.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});
  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  bool _isExpense = true;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _memoController = TextEditingController();
  
  String _selectedCategory = '食費';
  String _selectedAccount = '楽天ペイ'; 
  DateTime _selectedDate = DateTime.now();

  final List<String> _expenseCategories = ['食費', '日用品', '交通費', '趣味・交際費', '固定費'];
  final List<String> _incomeCategories = ['給与', '配当・投資利益', 'その他'];

  final List<String> _accounts = [
    '楽天ペイ', 'paypay', 'pasmo', 
    '楽天カード', 'eposカード', 'amazonカード',
  ];

  // ★ Pythonサーバーからデータを取得するテスト関数
  Future<void> fetchBalanceFromPython() async {
    // iOSシミュレータからMacのローカルサーバーにアクセスする場合は 127.0.0.1 でOKです
    // ※実機（iPhone）の場合は、MacのローカルIP（192.168.x.x）に変更する必要があります
    final url = Uri.parse('http://127.0.0.1:8000/api/balance'); 
    
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Pythonからの応答: ${data['rakuten_bank']}');
        
        // 成功したら画面にスナックバーで表示
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('通信成功！楽天銀行の残高: ${data['rakuten_bank']}円'),
              backgroundColor: Colors.green,
            )
          );
        }
      } else {
        print('通信エラー: ${response.statusCode}');
      }
    } catch (e) {
      print('接続失敗: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('通信失敗: サーバーが動いているか確認してください'), backgroundColor: Colors.red)
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _memoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _isExpense ? _expenseCategories : _incomeCategories;
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = categories.first;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('記録を追加'), centerTitle: true, backgroundColor: Theme.of(context).colorScheme.inversePrimary),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [ButtonSegment(value: true, label: Text('支出')), ButtonSegment(value: false, label: Text('収入'))],
              selected: {_isExpense},
              onSelectionChanged: (Set<bool> val) => setState(() => _isExpense = val.first),
            ),
            const SizedBox(height: 24),
            ListTile(
              title: const Text('日付'),
              subtitle: Text('${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}'),
              trailing: const Icon(Icons.calendar_today),
              shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.grey, width: 1), borderRadius: BorderRadius.circular(4)),
              onTap: () => _selectDate(context),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(prefixText: '¥ ', labelText: '金額', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(labelText: 'カテゴリー', border: OutlineInputBorder(), prefixIcon: Icon(Icons.category)),
              items: categories.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => _selectedCategory = val!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedAccount,
              decoration: const InputDecoration(labelText: '決済手段', border: OutlineInputBorder(), prefixIcon: Icon(Icons.payment)),
              items: _accounts.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => _selectedAccount = val!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _memoController,
              decoration: const InputDecoration(labelText: 'メモ・用途 (任意)', border: OutlineInputBorder(), prefixIcon: Icon(Icons.notes)),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () {
                int amount = int.tryParse(_amountController.text) ?? 0;
                if (amount > 0) {
                  context.read<AppState>().addTransaction(_selectedDate, _isExpense, amount, _selectedCategory, _selectedAccount, _memoController.text);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('保存しました')));
                  _amountController.clear();
                  _memoController.clear();
                  setState(() => _selectedDate = DateTime.now());
                }
              },
              child: const Text('保存する', style: TextStyle(fontSize: 18)),
            ),
            const SizedBox(height: 24),
            // ★ テスト通信用のボタンを追加
            OutlinedButton.icon(
              icon: const Icon(Icons.cloud_sync, color: Colors.blue),
              label: const Text('サーバー通信テスト (Python)'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: fetchBalanceFromPython,
            ),
          ],
        ),
      ),
    );
  }
}