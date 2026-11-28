import 'package:flutter/material.dart';
import '../models/aula.dart';
import '../models/status_aula.dart';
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
    _carregarAulas();
  }

  void _carregarAulas() {
    setState(() {
      _futureAulas = _aulaService.fetchAulas();
    });
  }

  void _abrirFormularioAgendamento() {
    final formKey = GlobalKey<FormState>();
    final alunoController = TextEditingController();
    final instrutorController = TextEditingController();
    final dataHoraController = TextEditingController();
    StatusAula statusSelecionado = StatusAula.agendada;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Agendar Nova Aula'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: alunoController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'ID do Aluno',
                          hintText: 'Ex: 101',
                        ),
                        validator: (value) {
                          if (value == null || int.tryParse(value) == null) {
                            return 'Digite um ID numérico válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: instrutorController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'ID do Instrutor',
                          hintText: 'Ex: 12',
                        ),
                        validator: (value) {
                          if (value == null || int.tryParse(value) == null) {
                            return 'Digite um ID numérico válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: dataHoraController,
                        decoration: const InputDecoration(
                          labelText: 'Data e Hora',
                          hintText: 'Ex: 10/12/2026 - 09:00',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Informe a data e o horário';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<StatusAula>(
                        value: statusSelecionado,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: StatusAula.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(status.name.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (novoStatus) {
                          if (novoStatus != null) {
                            setDialogState(() {
                              statusSelecionado = novoStatus;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancelar'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (formKey.currentState!.validate()) {
                      final novaAula = Aula(
                        alunoId: int.parse(alunoController.text),
                        instrutorId: int.parse(instrutorController.text),
                        dataHora: dataHoraController.text.trim(),
                        status: statusSelecionado,
                      );

                      try {
                        await _aulaService.createAula(novaAula);
                        if (!mounted) return;
                        Navigator.of(dialogContext).pop();
                        _carregarAulas();
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          const SnackBar(
                            content: Text('Aula agendada com sucesso!'),
                          ),
                        );
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(this.context).showSnackBar(
                          SnackBar(content: Text('Erro ao agendar: $e')),
                        );
                      }
                    }
                  },
                  child: const Text('Agendar'),
                ),
              ],
            );
          },
        );
      },
    );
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
            if (aulas.isEmpty) {
              return const Center(child: Text('Nenhuma aula agendada.'));
            }
            return ListView.builder(
              itemCount: aulas.length,
              itemBuilder: (context, index) {
                final aula = aulas[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    leading: const Icon(Icons.directions_car),
                    title: Text('Aula #${aula.id ?? "-"} - ${aula.dataHora}'),
                    subtitle: Text(
                      'Aluno #${aula.alunoId} • Instrutor #${aula.instrutorId} • ${aula.status.name.toUpperCase()}',
                    ),
                  ),
                );
              },
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormularioAgendamento,
        tooltip: 'Agendar Aula',
        child: const Icon(Icons.add),
      ),
    );
  }
}