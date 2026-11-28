import 'package:flutter/material.dart';
import 'telas/aulas_tela.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClickDrive',
      theme: ThemeData(useMaterial3: true),
      home: const AulasTela(),
    );
  }
}