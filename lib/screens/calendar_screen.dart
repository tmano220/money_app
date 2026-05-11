import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  // ★ 編集・削除用ダイアログを表示する関数
  void _showEditDialog(BuildContext context, Transaction transaction) {
    final appState = context.read<AppState>();
    final amountController = TextEditingController(text: transaction.amount.toString());
    final memoController = TextEditingController(text: transaction.memo);
    String selectedAccount = transaction.account;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder( // ダイアログ内での状態更新用
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('記録を編集'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: '金額', prefixText: '¥ '),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedAccount,
                      items: ['楽天ペイ', 'paypay', 'pasmo', '楽天カード', 'eposカード', 'amazonカード']
                          .map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) => setDialogState(() => selectedAccount = val!),
                      decoration: const InputDecoration(labelText: '決済手段'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: memoController,
                      decoration: const InputDecoration(labelText: 'メモ'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    appState.deleteTransaction(transaction);
                    Navigator.pop(context);
                  },
                  child: const Text('削除', style: TextStyle(color: Colors.red)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('キャンセル'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final newAmount = int.tryParse(amountController.text) ?? 0;
                    if (newAmount > 0) {
                      appState.updateTransaction(
                        transaction,
                        Transaction(
                          date: transaction.date,
                          isExpense: transaction.isExpense,
                          amount: newAmount,
                          category: transaction.category,
                          account: selectedAccount,
                          memo: memoController.text,
                        ),
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('更新'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final year = appState.currentMonth.year;
    final month = appState.currentMonth.month;

    final dailyTransactions = appState.transactions
        .where((t) => 
            t.date.year == appState.selectedDate.year && 
            t.date.month == appState.selectedDate.month && 
            t.date.day == appState.selectedDate.day)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios), onPressed: () => appState.changeMonth(-1)),
        title: Text('$year年${month.toString().padLeft(2, '0')}月', style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [IconButton(icon: const Icon(Icons.arrow_forward_ios), onPressed: () => appState.changeMonth(1))],
      ),
      body: Column(
        children: [
          // 曜日ヘッダー
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Expanded(child: Center(child: Text('Sun', style: TextStyle(color: Colors.red)))),
                Expanded(child: Center(child: Text('Mon', style: TextStyle(color: Colors.black54)))),
                Expanded(child: Center(child: Text('Tue', style: TextStyle(color: Colors.black54)))),
                Expanded(child: Center(child: Text('Wed', style: TextStyle(color: Colors.black54)))),
                Expanded(child: Center(child: Text('Thu', style: TextStyle(color: Colors.black54)))),
                Expanded(child: Center(child: Text('Fri', style: TextStyle(color: Colors.black54)))),
                Expanded(child: Center(child: Text('Sat', style: TextStyle(color: Colors.blue)))),
              ],
            ),
          ),
          // カレンダーグリッド
          SizedBox(
            height: 320,
            child: GridView.builder(
              padding: const EdgeInsets.all(0),
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1.0),
              itemCount: 42,
              itemBuilder: (context, index) => DateTile(index: index),
            ),
          ),
          // 選択日の明細リスト
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Colors.grey.withOpacity(0.1),
            child: Text('${appState.selectedDate.year}/${appState.selectedDate.month}/${appState.selectedDate.day} の明細'),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: dailyTransactions.length,
              itemBuilder: (context, index) {
                final t = dailyTransactions[index];
                return ListTile(
                  onTap: () => _showEditDialog(context, t), // ★ タップで編集ダイアログを表示
                  leading: Icon(t.isExpense ? Icons.remove_circle : Icons.add_circle, color: t.isExpense ? Colors.red : Colors.blue),
                  title: Text(t.memo.isNotEmpty ? t.memo : t.category),
                  subtitle: Text(t.account),
                  trailing: Text('${t.isExpense ? "-" : "+"}${t.amount}円', style: const TextStyle(fontWeight: FontWeight.bold)),
                );
              },
            ),
          ),
          // 月間合計
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE0E0E0)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('月間収入: ${appState.getMonthlyIncome(year, month)}円', style: const TextStyle(color: Colors.blue)),
                Text('月間支出: ${appState.getMonthlyExpense(year, month)}円', style: const TextStyle(color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DateTile extends StatelessWidget {
  final int index;
  const DateTile({super.key, required this.index});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final year = appState.currentMonth.year;
    final month = appState.currentMonth.month;
    final firstDay = DateTime(year, month, 1);
    int weekdayOffset = (firstDay.weekday % 7);
    DateTime date = firstDay.add(Duration(days: index - weekdayOffset));

    bool isCurrentMonth = date.month == month;
    bool isSelected = date.year == appState.selectedDate.year && date.month == appState.selectedDate.month && date.day == appState.selectedDate.day;
    
    return InkWell(
      onTap: () => appState.setSelectedDate(date),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE0E0E0), width: 0.2),
          color: isSelected ? Colors.blue.withOpacity(0.1) : Colors.transparent,
        ),
        child: Column(
          children: [
            Text('${date.day}', style: TextStyle(color: isCurrentMonth ? Colors.black : Colors.black26, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            if (appState.getDailyIncome(date) > 0) Text('${appState.getDailyIncome(date)}', style: const TextStyle(fontSize: 8, color: Colors.blue)),
            if (appState.getDailyExpense(date) > 0) Text('-${appState.getDailyExpense(date)}', style: const TextStyle(fontSize: 8, color: Colors.red)),
          ],
        ),
      ),
    );
  }
}