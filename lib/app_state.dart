import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  // ① アプリ全体で共有するデータ（初期値）
  int bankBalance = 1000000;   // 銀行・現金・カード等
  int investBalance = 1200000; // 投資信託など
  int pointBalance = 250000;   // ポイント

  // 総資産を計算して返すゲッター
  int get totalBalance => bankBalance + investBalance + pointBalance;

  // ② データを更新する関数
  void addTransaction(bool isExpense, int amount, String account) {
    // 支出ならマイナス、収入ならプラスにする
    int value = isExpense ? -amount : amount;

    // 今回はシンプルに、すべての入出金を「bankBalance」に反映させます
    bankBalance += value;

    // ③ 【重要】データが変わったことを全画面に通知し、再描画させる
    notifyListeners();
  }
}
