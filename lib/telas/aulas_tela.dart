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
  // Paleta ClickDrive (PDF)
  static const Color _bgColor = Color(0xFFFAF8F6);
  static const Color _surfaceColor = Color(0xFFFFFFFF);
  static const Color _borderColor = Color(0xFFECE7E2);
  static const Color _textPrimary = Color(0xFF1F1B1A);
  static const Color _textSecondary = Color(0xFF736C66);
  static const Color _primaryRed = Color(0xFFC4434C);
  static const Color _softRedBg = Color(0xFFFDF2F2);
  static const Color _softRedSelection = Color(0xFFFBE3E4);
  static const Color _redText = Color(0xFF9F3038);

  final AulaService _aulaService = AulaService();
  late Future<List<Aula>> _futureAulas;
  int _filtroSelecionado = 0; // 0 = Próximas, 1 = Histórico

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

  bool _isHistorico(StatusAula status) {
    final nome = status.name.toLowerCase();
    return nome == 'concluida' || nome == 'cancelada';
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
              backgroundColor: _surfaceColor,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: _borderColor),
              ),
              title: const Text(
                'Agendar aula',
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
                      _buildCampoLabel('ID DO ALUNO'),
                      TextFormField(
                        controller: alunoController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration('Ex: 101'),
                        validator: (value) {
                          if (value == null || int.tryParse(value) == null) {
                            return 'Digite um ID numérico válido';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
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
                      _buildCampoLabel('DATA E HORA'),
                      TextFormField(
                        controller: dataHoraController,
                        decoration: _inputDecoration('Ex: 10/12/2026 - 09:00'),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Informe a data e o horário';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildCampoLabel('STATUS'),
                      DropdownButtonFormField<StatusAula>(
                        value: statusSelecionado,
                        decoration: _inputDecoration(''),
                        dropdownColor: _surfaceColor,
                        items: StatusAula.values.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(
                              _formatarNomeStatus(status),
                              style: const TextStyle(color: _textPrimary),
                            ),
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
                  child: const Text(
                    'Agendar aula',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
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

  String _formatarNomeStatus(StatusAula status) {
    final nome = status.name;
    if (nome.isEmpty) return nome;
    return nome[0].toUpperCase() + nome.substring(1).toLowerCase();
  }

  Widget _buildFiltroPilula({
    required String label,
    required int quantidade,
    required bool selecionado,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selecionado ? _softRedSelection : _surfaceColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selecionado ? _primaryRed : _borderColor,
            width: 1,
          ),
        ),
        child: Text(
          '$label • $quantidade',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: selecionado ? _redText : _textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(StatusAula status) {
    Color bgColor;
    Color textColor;
    Color dotColor;

    switch (status.name.toLowerCase()) {
      case 'confirmada':
        bgColor = const Color(0xFFE6F4EA);
        textColor = const Color(0xFF137333);
        dotColor = const Color(0xFF137333);
        break;
      case 'cancelada':
        bgColor = _softRedBg;
        textColor = _redText;
        dotColor = _redText;
        break;
      case 'concluida':
        bgColor = const Color(0xFFF1F3F4);
        textColor = const Color(0xFF3C4043);
        dotColor = const Color(0xFF5F6368);
        break;
      default: // agendada / solicitada
        bgColor = const Color(0xFFFEF7E0);
        textColor = const Color(0xFFB06000);
        dotColor = const Color(0xFFB06000);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            _formatarNomeStatus(status),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAulaCard(Aula aula) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _softRedBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.directions_car_outlined,
              color: Color(0xFFE0626A),
              size: 24,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  aula.dataHora,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Aula #${aula.id ?? "-"} • Instrutor #${aula.instrutorId} • Aluno #${aula.alunoId}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: _textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _buildStatusBadge(aula.status),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: _textSecondary,
          ),
        ],
      ),
    );
  }

  Widget _buildCardAgendarMais() {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quer praticar mais?',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Veja os horários livres do seu instrutor e reserve a próxima aula.',
            style: TextStyle(
              fontSize: 14,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _abrirFormularioAgendamento,
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Agendar aula',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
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
        title: const Text(
          'Minhas aulas',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: FutureBuilder<List<Aula>>(
        future: _futureAulas,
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

          final todasAulas = snapshot.data!;
          final proximas = todasAulas.where((a) => !_isHistorico(a.status)).toList();
          final historico = todasAulas.where((a) => _isHistorico(a.status)).toList();
          final aulasExibidas = _filtroSelecionado == 0 ? proximas : historico;

          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              Row(
                children: [
                  _buildFiltroPilula(
                    label: 'Próximas',
                    quantidade: proximas.length,
                    selecionado: _filtroSelecionado == 0,
                    onTap: () => setState(() => _filtroSelecionado = 0),
                  ),
                  const SizedBox(width: 8),
                  _buildFiltroPilula(
                    label: 'Histórico',
                    quantidade: historico.length,
                    selecionado: _filtroSelecionado == 1,
                    onTap: () => setState(() => _filtroSelecionado = 1),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (aulasExibidas.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: _surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _borderColor),
                  ),
                  child: const Center(
                    child: Text(
                      'Nenhuma aula nesta categoria.',
                      style: TextStyle(color: _textSecondary, fontSize: 14),
                    ),
                  ),
                )
              else
                ...aulasExibidas.map(_buildAulaCard),
              _buildCardAgendarMais(),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: _primaryRed,
        foregroundColor: Colors.white,
        elevation: 2,
        onPressed: _abrirFormularioAgendamento,
        tooltip: 'Agendar aula',
        child: const Icon(Icons.add),
      ),
    );
  }
}