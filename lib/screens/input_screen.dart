import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class InputScreen extends StatefulWidget {
  const InputScreen({super.key});
  @override
  State<InputScreen> createState() => _InputScreenState();
}

class _InputScreenState extends State<InputScreen> {
  bool _isExpense = true;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _memoController = TextEditingController(); // ★メモ用のコントローラーを追加
  
  String _selectedCategory = '食費';
  String _selectedAccount = '楽天銀行';
  DateTime _selectedDate = DateTime.now();

  final List<String> _expenseCategories = ['食費', '日用品', '交通費', '趣味・交際費', '固定費'];
  final List<String> _incomeCategories = ['給与', '配当・投資利益', 'その他'];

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
    _memoController.dispose(); // ★メモリ解放
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categories = _isExpense ? _expenseCategories : _incomeCategories;
    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = categories.first;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('記録を追加'), 
        centerTitle: true, 
        backgroundColor: Theme.of(context).colorScheme.inversePrimary
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('支出')), 
                ButtonSegment(value: false, label: Text('収入'))
              ],
              selected: {_isExpense},
              onSelectionChanged: (Set<bool> val) => setState(() => _isExpense = val.first),
            ),
            const SizedBox(height: 24),
            ListTile(
              title: const Text('日付'),
              subtitle: Text('${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}'),
              trailing: const Icon(Icons.calendar_today),
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: Colors.grey, width: 1),
                borderRadius: BorderRadius.circular(4),
              ),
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
              items: categories.map((String category) => DropdownMenuItem<String>(value: category, child: Text(category))).toList(),
              onChanged: (String? newValue) => setState(() => _selectedCategory = newValue!),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedAccount,
              decoration: const InputDecoration(labelText: '口座・決済手段', border: OutlineInputBorder(), prefixIcon: Icon(Icons.credit_card)),
              items: ['楽天銀行', '楽天カード', '楽天ペイ', '現金'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => _selectedAccount = val!),
            ),
            const SizedBox(height: 16),
            
            // ★ メモ入力欄を追加
            TextField(
              controller: _memoController,
              decoration: const InputDecoration(
                labelText: 'メモ・用途 (任意)', 
                border: OutlineInputBorder(), 
                prefixIcon: Icon(Icons.notes)
              ),
            ),
            const SizedBox(height: 32),

            ElevatedButton(
              style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
              onPressed: () {
                int amount = int.tryParse(_amountController.text) ?? 0;
                if (amount > 0) {
                  // ★ カテゴリーとメモの情報を追加して保存
                  context.read<AppState>().addTransaction(
                    _selectedDate, 
                    _isExpense, 
                    amount, 
                    _selectedCategory, 
                    _selectedAccount, 
                    _memoController.text
                  );
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${_selectedDate.month}/${_selectedDate.day} の記録を保存しました'))
                  );
                  // 入力内容をリセット
                  _amountController.clear();
                  _memoController.clear(); 
                  setState(() => _selectedDate = DateTime.now());
                }
              },
              child: const Text('保存する', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}