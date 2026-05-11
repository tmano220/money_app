import 'package:flutter/material.dart';

class Transaction {
  final DateTime date;
  final bool isExpense;
  final int amount;
  final String category;
  final String account;
  final String memo;

  Transaction({
    required this.date,
    required this.isExpense,
    required this.amount,
    required this.category,
    required this.account,
    required this.memo,
  });
}

class AppState extends ChangeNotifier {
  int rakutenBank = 0;
  int shimaneBank = 0;
  int aozoraBank = 0;
  int rakutenPay = 0;
  int payPay = 0;
  int pasmo = 0;
  int rakutenCard = 0;
  int eposCard = 0;
  int amazonCard = 0;
  int investBalance = 0;
  int pointBalance = 0;

  int get totalBalance => 
      rakutenBank + shimaneBank + aozoraBank + 
      rakutenPay + payPay + pasmo + 
      rakutenCard + eposCard + amazonCard + 
      investBalance + pointBalance;

  DateTime currentMonth = DateTime.now();
  DateTime selectedDate = DateTime.now();
  List<Transaction> transactions = [];

  void changeMonth(int increment) {
    currentMonth = DateTime(currentMonth.year, currentMonth.month + increment);
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  // 残高を操作する共通ロジック
  void _updateBalance(String account, int value) {
    switch (account) {
      case '楽天銀行': rakutenBank += value; break;
      case 'しまね銀行': shimaneBank += value; break;
      case 'あおぞら銀行': aozoraBank += value; break;
      case '楽天ペイ': rakutenPay += value; break;
      case 'paypay': payPay += value; break;
      case 'pasmo': pasmo += value; break;
      case '楽天カード': rakutenCard += value; break;
      case 'eposカード': eposCard += value; break;
      case 'amazonカード': amazonCard += value; break;
      case '投資信託': investBalance += value; break;
      case 'ポイント': pointBalance += value; break;
    }
  }

  void addTransaction(DateTime date, bool isExpense, int amount, String category, String account, String memo) {
    _updateBalance(account, isExpense ? -amount : amount);
    transactions.add(Transaction(
      date: date, isExpense: isExpense, amount: amount, 
      category: category, account: account, memo: memo
    ));
    notifyListeners();
  }

  // ★ 削除機能（残高を逆算して戻す）
  void deleteTransaction(Transaction t) {
    _updateBalance(t.account, t.isExpense ? t.amount : -t.amount);
    transactions.remove(t);
    notifyListeners();
  }

  // ★ 更新機能（古い残高を戻して、新しい残高を適用）
  void updateTransaction(Transaction oldT, Transaction newT) {
    // 古い分を差し戻す
    _updateBalance(oldT.account, oldT.isExpense ? oldT.amount : -oldT.amount);
    // 新しい分を適用
    _updateBalance(newT.account, newT.isExpense ? -newT.amount : newT.amount);
    
    int index = transactions.indexOf(oldT);
    if (index != -1) {
      transactions[index] = newT;
    }
    notifyListeners();
  }

  int getMonthlyIncome(int year, int month) => transactions.where((t) => t.date.year == year && t.date.month == month && !t.isExpense).fold(0, (sum, t) => sum + t.amount);
  int getMonthlyExpense(int year, int month) => transactions.where((t) => t.date.year == year && t.date.month == month && t.isExpense).fold(0, (sum, t) => sum + t.amount);
  int getDailyIncome(DateTime date) => transactions.where((t) => t.date.year == date.year && t.date.month == date.month && t.date.day == date.day && !t.isExpense).fold(0, (sum, t) => sum + t.amount);
  int getDailyExpense(DateTime date) => transactions.where((t) => t.date.year == date.year && t.date.month == date.month && t.date.day == date.day && t.isExpense).fold(0, (sum, t) => sum + t.amount);
}