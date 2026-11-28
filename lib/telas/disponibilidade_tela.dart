import 'package:flutter/material.dart';
import '../models/disponibilidade.dart';
import '../services/disponibilidade_service.dart';

class DisponibilidadeTela extends StatefulWidget {
  const DisponibilidadeTela({super.key});

  @override
  State<DisponibilidadeTela> createState() => _DisponibilidadeTelaState();
}

class _DisponibilidadeTelaState extends State<DisponibilidadeTela> {
  final DisponibilidadeService _service = DisponibilidadeService();
  late Future<List<Disponibilidade>> _futureDisponibilidades;

  @override
  void initState() {
    super.initState();
    _futureDisponibilidades = _service.fetchDisponibilidades();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agenda e Disponibilidade')),
      body: FutureBuilder<List<Disponibilidade>>(
        future: _futureDisponibilidades,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Erro: ${snapshot.error}'));
          }
          if (snapshot.hasData) {
            final lista = snapshot.data!;
            if (lista.isEmpty) {
              return const Center(
                child: Text('Nenhum horário disponível cadastrado.'),
              );
            }
            return ListView.builder(
              itemCount: lista.length,
              itemBuilder: (context, index) {
                final item = lista[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.schedule),
                    title: Text(item.diaSemana),
                    subtitle: Text('${item.horaInicio} até ${item.horaFim}'),
                    trailing: Text('Instrutor #${item.instrutorId}'),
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