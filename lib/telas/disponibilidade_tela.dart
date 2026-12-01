import 'package:flutter/material.dart';
import '../models/disponibilidade.dart';
import '../services/disponibilidade_service.dart';

class DisponibilidadeTela extends StatefulWidget {
  const DisponibilidadeTela({super.key});

  @override
  State<DisponibilidadeTela> createState() => _DisponibilidadeTelaState();
}

class _DisponibilidadeTelaState extends State<DisponibilidadeTela> {
  // Paleta ClickDrive (PDF)
  static const Color _bgColor = Color(0xFFFAF8F6);
  static const Color _surfaceColor = Color(0xFFFFFFFF);
  static const Color _borderColor = Color(0xFFECE7E2);
  static const Color _textPrimary = Color(0xFF1F1B1A);
  static const Color _textSecondary = Color(0xFF736C66);
  static const Color _primaryRed = Color(0xFFC4434C);
  static const Color _softRedBg = Color(0xFFFDF2F2);
  static const Color _redText = Color(0xFF9F3038);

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

  String _obterSiglaDia(String diaSemana) {
    final limpo = diaSemana.trim().toUpperCase();
    if (limpo.length >= 3) {
      return limpo.substring(0, 3);
    }
    return limpo.isEmpty ? 'DIA' : limpo;
  }

  Widget _buildCampoLabel(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        texto,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: _textSecondary,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: _textSecondary, fontSize: 14),
      filled: true,
      fillColor: _bgColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _primaryRed, width: 1.5),
      ),
    );
  }

  void _confirmarExclusao(Disponibilidade disp) {
    if (disp.id == null) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: _surfaceColor,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: _borderColor),
          ),
          title: const Text(
            'Excluir horário',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Text(
            'Tem certeza que deseja excluir a disponibilidade de ${disp.diaSemana} (${disp.horaInicio} - ${disp.horaFim})?',
            style: const TextStyle(color: _textSecondary, fontSize: 14),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(foregroundColor: _textSecondary),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
              child: const Text(
                'Excluir',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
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
          backgroundColor: _surfaceColor,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: _borderColor),
          ),
          title: const Text(
            'Novo horário',
            style: TextStyle(
              color: _textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCampoLabel('ID DO INSTRUTOR'),
                  TextFormField(
                    controller: instrutorController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration('Ex: 12'),
                    validator: (value) {
                      if (value == null || int.tryParse(value) == null) {
                        return 'Digite um ID numérico válido';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildCampoLabel('DIA DA SEMANA'),
                  TextFormField(
                    controller: diaSemanaController,
                    decoration: _inputDecoration('Ex: Segunda-feira'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe o dia da semana';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildCampoLabel('HORA INÍCIO'),
                  TextFormField(
                    controller: horaInicioController,
                    decoration: _inputDecoration('Ex: 08:00'),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Informe a hora de início';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildCampoLabel('HORA FIM'),
                  TextFormField(
                    controller: horaFimController,
                    decoration: _inputDecoration('Ex: 12:00'),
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
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              style: TextButton.styleFrom(foregroundColor: _textSecondary),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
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
              child: const Text(
                'Salvar',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHorarioCard(Disponibilidade item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _softRedBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _obterSiglaDia(item.diaSemana),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _redText,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.horaInicio} - ${item.horaFim}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.diaSemana} • Instrutor #${item.instrutorId}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: _textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded, color: _redText),
            tooltip: 'Excluir Disponibilidade',
            onPressed: () => _confirmarExclusao(item),
          ),
        ],
      ),
    );
  }

  Widget _buildAvisoProtecao() {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 80),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, color: _textSecondary, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'Dias com aula solicitada ou confirmada ficam protegidos até você responder ou a aula acontecer.',
              style: TextStyle(
                fontSize: 13,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        backgroundColor: _bgColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Meus horários',
              style: TextStyle(
                color: _textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'Repetem toda semana • aulas de 1 hora',
              style: TextStyle(
                color: _textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<List<Disponibilidade>>(
        future: _futureDisponibilidades,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Erro: ${snapshot.error}',
                style: const TextStyle(color: _textSecondary),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(color: _primaryRed),
            );
          }

          final lista = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            children: [
              if (lista.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: const Center(
                    child: Text(
                      'Nenhum horário disponível cadastrado.',
                      style: TextStyle(color: _textSecondary, fontSize: 14),
                    ),
                  ),
                )
              else
                ...lista.map(_buildHorarioCard),
              _buildAvisoProtecao(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryRed,
        foregroundColor: Colors.white,
        elevation: 2,
        onPressed: _abrirFormularioCadastro,
        tooltip: 'Cadastrar Disponibilidade',
        child: const Icon(Icons.add),
      ),
    );
  }
}