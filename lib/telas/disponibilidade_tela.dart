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
    _carregarDisponibilidades();
  }

  void _carregarDisponibilidades() {
    setState(() {
      _futureDisponibilidades = _service.fetchDisponibilidades();
    });
  }

  void _confirmarExclusao(Disponibilidade disp) {
    if (disp.id == null) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Excluir Disponibilidade'),
          content: Text(
            'Tem certeza que deseja excluir a disponibilidade de ${disp.diaSemana} (${disp.horaInicio} - ${disp.horaFim})?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  await _service.deleteDisponibilidade(disp.id!);
                  if (!mounted) return;
                  Navigator.of(dialogContext).pop();
                  _carregarDisponibilidades();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Disponibilidade excluída com sucesso!'),
                    ),
                  );
                } catch (e) {
                  if (!mounted) return;
                  Navigator.of(dialogContext).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erro ao excluir: $e')),
                  );
                }
              },
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
  }

  void _abrirFormularioCadastro() {
    final formKey = GlobalKey<FormState>();
    final instrutorController = TextEditingController();
    final diaSemanaController = TextEditingController();
    final horaInicioController = TextEditingController();
    final horaFimController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Nova Disponibilidade'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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
                    controller: diaSemanaController,
                    decoration: const InputDecoration(
                      labelText: 'Dia da Semana',
                      hintText: 'Ex: Segunda-feira',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o dia da semana';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: horaInicioController,
                    decoration: const InputDecoration(
                      labelText: 'Hora Início',
                      hintText: 'Ex: 08:00',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe a hora de início';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: horaFimController,
                    decoration: const InputDecoration(
                      labelText: 'Hora Fim',
                      hintText: 'Ex: 12:00',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe a hora de término';
                      }
                      return null;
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
                  final novaDisp = Disponibilidade(
                    instrutorId: int.parse(instrutorController.text),
                    diaSemana: diaSemanaController.text.trim(),
                    horaInicio: horaInicioController.text.trim(),
                    horaFim: horaFimController.text.trim(),
                  );

                  try {
                    await _service.createDisponibilidade(novaDisp);
                    if (!mounted) return;
                    Navigator.of(dialogContext).pop();
                    _carregarDisponibilidades();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Disponibilidade cadastrada com sucesso!'),
                      ),
                    );
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Erro ao cadastrar: $e')),
                    );
                  }
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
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
                    subtitle: Text(
                      '${item.horaInicio} até ${item.horaFim} • Instrutor #${item.instrutorId}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      tooltip: 'Excluir Disponibilidade',
                      onPressed: () => _confirmarExclusao(item),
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
        onPressed: _abrirFormularioCadastro,
        tooltip: 'Cadastrar Disponibilidade',
        child: const Icon(Icons.add),
      ),
    );
  }
}