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
  String _selectedCategory = '食費';
  String _selectedAccount = '楽天銀行';

  @override
  Widget build(BuildContext context) {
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
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.right,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(prefixText: '¥ ', labelText: '金額', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _selectedAccount,
              decoration: const InputDecoration(labelText: '口座・決済手段', border: OutlineInputBorder()),
              items: ['楽天銀行', '楽天カード', '楽天ペイ', '現金'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
              onChanged: (val) => setState(() => _selectedAccount = val!),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                int amount = int.tryParse(_amountController.text) ?? 0;
                if (amount > 0) {
                  context.read<AppState>().addTransaction(_isExpense, amount, _selectedAccount);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('保存しました')));
                  _amountController.clear();
                }
              },
              child: const Text('保存する'),
            ),
          ],
        ),
      ),
    );
  }
}