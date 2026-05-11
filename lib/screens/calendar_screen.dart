import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_state.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final year = appState.currentMonth.year;
    final month = appState.currentMonth.month;

    final monthlyIncome = appState.getMonthlyIncome(year, month);
    final monthlyExpense = appState.getMonthlyExpense(year, month);
    final monthlyTotal = monthlyIncome - monthlyExpense;

    // ★ 選択されている「特定の日付」の取引だけを抽出
    final dailyTransactions = appState.transactions
        .where((t) => 
            t.date.year == appState.selectedDate.year && 
            t.date.month == appState.selectedDate.month && 
            t.date.day == appState.selectedDate.day)
        .toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () => appState.changeMonth(-1),
        ),
        title: Text(
          '$year年${month.toString().padLeft(2, '0')}月',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: () => appState.changeMonth(1),
          ),
        ],
      ),
      body: Column(
        children: [
          // 曜日ヘッダー
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: Colors.white,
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
            height: 350, // 高さを固定、または調整
            child: GridView.builder(
              padding: const EdgeInsets.all(0),
              physics: const NeverScrollableScrollPhysics(), // カレンダー自体はスクロールさせない
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1.0,
              ),
              itemCount: 42,
              itemBuilder: (context, index) {
                return DateTile(index: index);
              },
            ),
          ),
          
          // 選択された日付の表示
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Colors.grey.withOpacity(0.1),
            child: Text(
              '${appState.selectedDate.year}/${appState.selectedDate.month}/${appState.selectedDate.day} の明細',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          
          // ★ 選択された日付のリスト表示エリア
          Expanded(
            child: dailyTransactions.isEmpty
                ? const Center(
                    child: Text('この日の記録はありません', style: TextStyle(color: Colors.grey)),
                  )
                : ListView.builder(
                    itemCount: dailyTransactions.length,
                    itemBuilder: (context, index) {
                      final t = dailyTransactions[index];
                      return ListTile(
                        leading: Icon(
                          t.isExpense ? Icons.remove_circle : Icons.add_circle,
                          color: t.isExpense ? Colors.red : Colors.blue,
                        ),
                        title: Text(t.memo.isNotEmpty ? t.memo : t.category),
                        subtitle: Text(t.account),
                        trailing: Text(
                          '${t.isExpense ? "-" : "+"}${t.amount}円',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: t.isExpense ? Colors.red : Colors.blue,
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // 月間合計エリア（最下部に配置）
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Text('月間収入: $monthlyIncome円', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                Text('月間支出: $monthlyExpense円', style: const TextStyle(fontSize: 12, color: Colors.red)),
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
    final totalDaysInMonth = DateTime(year, month + 1, 0).day;
    int weekdayOffset = (firstDay.weekday % 7);

    int gridIndex = index;
    DateTime date;
    
    if (gridIndex < weekdayOffset) {
      date = firstDay.subtract(Duration(days: weekdayOffset - gridIndex));
    } else if (gridIndex < weekdayOffset + totalDaysInMonth) {
      date = firstDay.add(Duration(days: gridIndex - weekdayOffset));
    } else {
      date = firstDay.add(Duration(days: gridIndex - weekdayOffset));
    }

    bool isCurrentMonth = date.month == month;
    bool isToday = date.year == DateTime.now().year && date.month == DateTime.now().month && date.day == DateTime.now().day;
    
    // ★ このタイルが「現在選択されている日」かどうか
    bool isSelected = date.year == appState.selectedDate.year && 
                      date.month == appState.selectedDate.month && 
                      date.day == appState.selectedDate.day;

    Color textColor;
    if (isCurrentMonth) {
      if (date.weekday == DateTime.sunday) textColor = Colors.red;
      else if (date.weekday == DateTime.saturday) textColor = Colors.blue;
      else textColor = Colors.black87;
    } else {
      textColor = Colors.black26;
    }

    // デコレーション設定
    BoxDecoration? decoration;
    if (isSelected) {
      // 選択されている日は塗りつぶし
      decoration = BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        border: Border.all(color: Theme.of(context).colorScheme.primary),
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(4),
      );
    } else if (isToday) {
      // 今日は枠線のみ
      decoration = BoxDecoration(
        border: Border.all(color: Colors.orange),
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(4),
      );
    }

    final dailyIncome = appState.getDailyIncome(date);
    final dailyExpense = appState.getDailyExpense(date);

    return InkWell(
      onTap: () => appState.setSelectedDate(date), // ★ タップで選択日を更新
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFE0E0E0), width: 0.2),
          color: isSelected ? Colors.blue.withOpacity(0.05) : Colors.transparent,
        ),
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: decoration,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 14, 
                  color: textColor, 
                  fontWeight: isSelected || isCurrentMonth ? FontWeight.bold : FontWeight.normal
                ),
              ),
              if (dailyIncome > 0)
                Text('$dailyIncome', style: const TextStyle(fontSize: 8, color: Colors.blue), overflow: TextOverflow.ellipsis),
              if (dailyExpense > 0)
                Text('-$dailyExpense', style: const TextStyle(fontSize: 8, color: Colors.red), overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}