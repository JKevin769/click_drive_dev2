import 'package:flutter/material.dart';
import 'telas/aulas_tela.dart';
import 'telas/disponibilidade_tela.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ClickDrive',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFFAF8F6),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFC4434C),
          primary: const Color(0xFFC4434C),
          surface: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF1F1B1A),
          outline: const Color(0xFFECE7E2),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFFAF8F6),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleTextStyle: TextStyle(
            color: Color(0xFF1F1B1A),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
          iconTheme: IconThemeData(color: Color(0xFF1F1B1A)),
        ),
      ),
      home: const PaginaPrincipal(),
    );
  }
}

class PaginaPrincipal extends StatefulWidget {
  const PaginaPrincipal({super.key});

  @override
  State<PaginaPrincipal> createState() => _PaginaPrincipalState();
}

class _PaginaPrincipalState extends State<PaginaPrincipal> {
  int _indiceSelecionado = 0;

  static const List<Widget> _telas = <Widget>[
    AulasTela(),
    DisponibilidadeTela(),
  ];

  void _aoTocarNaAba(int indice) {
    setState(() {
      _indiceSelecionado = indice;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _telas[_indiceSelecionado],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: Color(0xFFECE7E2), width: 1),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _indiceSelecionado,
          backgroundColor: const Color(0xFFFFFFFF),
          elevation: 0,
          selectedItemColor: const Color(0xFFC4434C),
          unselectedItemColor: const Color(0xFF736C66),
          selectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          onTap: _aoTocarNaAba,
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.directions_car_outlined),
              activeIcon: Icon(Icons.directions_car),
              label: 'Aulas',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_month_outlined),
              activeIcon: Icon(Icons.calendar_month),
              label: 'Horários',
            ),
          ],
        ),
      ),
    );
  }
}