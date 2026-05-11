import 'dart:convert'; // JSON変換用に追加
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // 追加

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

  // ★ TransactionオブジェクトをJSON（Map）に変換する
  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'isExpense': isExpense,
    'amount': amount,
    'category': category,
    'account': account,
    'memo': memo,
  };

  // ★ JSON（Map）からTransactionオブジェクトを作成する
  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
    date: DateTime.parse(json['date']),
    isExpense: json['isExpense'],
    amount: json['amount'],
    category: json['category'],
    account: json['account'],
    memo: json['memo'],
  );
}

class AppState extends ChangeNotifier {
  // 各残高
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

  // ★ 起動時にデータを読み込む関数
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. 各残高の読み込み
    rakutenBank = prefs.getInt('rakutenBank') ?? 0;
    shimaneBank = prefs.getInt('shimaneBank') ?? 0;
    aozoraBank = prefs.getInt('aozoraBank') ?? 0;
    rakutenPay = prefs.getInt('rakutenPay') ?? 0;
    payPay = prefs.getInt('payPay') ?? 0;
    pasmo = prefs.getInt('pasmo') ?? 0;
    rakutenCard = prefs.getInt('rakutenCard') ?? 0;
    eposCard = prefs.getInt('eposCard') ?? 0;
    amazonCard = prefs.getInt('amazonCard') ?? 0;
    investBalance = prefs.getInt('investBalance') ?? 0;
    pointBalance = prefs.getInt('pointBalance') ?? 0;

    // 2. 取引リストの読み込み（JSONからデコード）
    final String? encodedData = prefs.getString('transactions');
    if (encodedData != null) {
      final List<dynamic> decodedData = json.decode(encodedData);
      transactions = decodedData.map((item) => Transaction.fromJson(item)).toList();
    }
    
    notifyListeners();
  }

  // ★ 現在の状態を保存する内部関数
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // 1. 各残高の保存
    prefs.setInt('rakutenBank', rakutenBank);
    prefs.setInt('shimaneBank', shimaneBank);
    prefs.setInt('aozoraBank', aozoraBank);
    prefs.setInt('rakutenPay', rakutenPay);
    prefs.setInt('payPay', payPay);
    prefs.setInt('pasmo', pasmo);
    prefs.setInt('rakutenCard', rakutenCard);
    prefs.setInt('eposCard', eposCard);
    prefs.setInt('amazonCard', amazonCard);
    prefs.setInt('investBalance', investBalance);
    prefs.setInt('pointBalance', pointBalance);

    // 2. 取引リストの保存（JSONにエンコード）
    final String encodedData = json.encode(transactions.map((t) => t.toJson()).toList());
    prefs.setString('transactions', encodedData);
  }

  void changeMonth(int increment) {
    currentMonth = DateTime(currentMonth.year, currentMonth.month + increment);
    notifyListeners();
  }

  void setSelectedDate(DateTime date) {
    selectedDate = date;
    notifyListeners();
  }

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
    _saveData(); // ★ 保存
    notifyListeners();
  }

  void deleteTransaction(Transaction t) {
    _updateBalance(t.account, t.isExpense ? t.amount : -t.amount);
    transactions.remove(t);
    _saveData(); // ★ 保存
    notifyListeners();
  }

  void updateTransaction(Transaction oldT, Transaction newT) {
    _updateBalance(oldT.account, oldT.isExpense ? oldT.amount : -oldT.amount);
    _updateBalance(newT.account, newT.isExpense ? -newT.amount : newT.amount);
    int index = transactions.indexOf(oldT);
    if (index != -1) transactions[index] = newT;
    _saveData(); // ★ 保存
    notifyListeners();
  }

  int getMonthlyIncome(int year, int month) => transactions.where((t) => t.date.year == year && t.date.month == month && !t.isExpense).fold(0, (sum, t) => sum + t.amount);
  int getMonthlyExpense(int year, int month) => transactions.where((t) => t.date.year == year && t.date.month == month && t.isExpense).fold(0, (sum, t) => sum + t.amount);
  int getDailyIncome(DateTime date) => transactions.where((t) => t.date.year == date.year && t.date.month == date.month && t.date.day == date.day && !t.isExpense).fold(0, (sum, t) => sum + t.amount);
  int getDailyExpense(DateTime date) => transactions.where((t) => t.date.year == date.year && t.date.month == date.month && t.date.day == date.day && t.isExpense).fold(0, (sum, t) => sum + t.amount);
}