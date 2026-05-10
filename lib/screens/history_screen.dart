import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('履歴'), centerTitle: true),
      body: const Center(child: Text('履歴機能は今後実装予定です')),
    );
  }
}