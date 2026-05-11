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
  int bankBalance = 1000000;
  int investBalance = 1200000;
  int pointBalance = 250000;

  int get totalBalance => bankBalance + investBalance + pointBalance;

  DateTime currentMonth = DateTime.now();
  
  // ★ 選択中の日付（初期値は今日）
  DateTime selectedDate = DateTime.now();

  List<Transaction> transactions = [];

  void changeMonth(int increment) {
    currentMonth = DateTime(currentMonth.year, currentMonth.month + increment);
    notifyListeners();
  }

  // ★ 選択中の日付を更新する関数
  void setSelectedDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

  void addTransaction(DateTime date, bool isExpense, int amount, String category, String account, String memo) {
    int value = isExpense ? -amount : amount;

    if (account == '楽天銀行' || account == '楽天カード' || account == '楽天ペイ') {
      bankBalance += value;
    } else if (account == '現金') {
      bankBalance += value;
    }

    transactions.add(Transaction(
      date: date,
      isExpense: isExpense,
      amount: amount,
      category: category,
      account: account,
      memo: memo,
    ));

    notifyListeners();
  }

  int getMonthlyIncome(int year, int month) {
    return transactions
        .where((t) => t.date.year == year && t.date.month == month && !t.isExpense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int getMonthlyExpense(int year, int month) {
    return transactions
        .where((t) => t.date.year == year && t.date.month == month && t.isExpense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int getDailyIncome(DateTime date) {
    return transactions
        .where((t) => t.date.year == date.year && t.date.month == date.month && t.date.day == date.day && !t.isExpense)
        .fold(0, (sum, t) => sum + t.amount);
  }

  int getDailyExpense(DateTime date) {
    return transactions
        .where((t) => t.date.year == date.year && t.date.month == date.month && t.date.day == date.day && t.isExpense)
        .fold(0, (sum, t) => sum + t.amount);
  }
}