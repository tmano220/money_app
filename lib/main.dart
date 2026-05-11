import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app_state.dart';
import 'main_container.dart';

void main() async {
  // ★ 非同期処理（保存データの読み込み）を行うために必須のまじない
  WidgetsFlutterBinding.ensureInitialized();
  
  final appState = AppState();
  // ★ 起動時にデータを読み込む
  await appState.loadData();

  runApp(
    ChangeNotifierProvider.value( // ★ すでに作成済みのappStateを使うため「.value」を使用
      value: appState,
      child: const MoneyApp(),
    ),
  );
}

class MoneyApp extends StatelessWidget {
  const MoneyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Money App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const MainContainer(),
      debugShowCheckedModeBanner: false,
    );
  }
}