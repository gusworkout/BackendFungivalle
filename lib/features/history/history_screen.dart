import 'package:flutter/material.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Historial',
       style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),)),
      body: const Center(
        child: Text('Tus hallazgos irán aquí',
         style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
         ),
      ),
    );
  }
}
