import 'package:flutter/material.dart';
import '../models/aula.dart';
import '../services/aula_service.dart';

class AulasTela extends StatefulWidget {
  const AulasTela({super.key});

  @override
  State<AulasTela> createState() => _AulasTelaState();
}

class _AulasTelaState extends State<AulasTela> {
  final AulaService _aulaService = AulaService();
  late Future<List<Aula>> _futureAulas;

  @override
  void initState() {
    super.initState();
    _futureAulas = _aulaService.fetchAulas();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minhas Aulas')),
      body: FutureBuilder<List<Aula>>(
        future: _futureAulas,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          if (snapshot.hasData) {
            final aulas = snapshot.data!;
            return ListView.builder(
              itemCount: aulas.length,
              itemBuilder: (context, index) {
                final aula = aulas[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text('Aula #${aula.id ?? "-"} - ${aula.dataHora}'),
                    subtitle: Text('Status: ${aula.status.name.toUpperCase()}'),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}