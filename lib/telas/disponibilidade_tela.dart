import 'package:flutter/material.dart';
import '../dados/aulas_mock.dart';

class _HorarioDia {
  final String sigla;
  final String nomeCompleto;
  String? horaInicio;
  String? horaFim;

  _HorarioDia({
    required this.sigla,
    required this.nomeCompleto,
    this.horaInicio,
    this.horaFim,
  });

  bool get temHorario => horaInicio != null && horaFim != null;
}

class DisponibilidadeTela extends StatefulWidget {
  const DisponibilidadeTela({super.key});

  @override
  State<DisponibilidadeTela> createState() => _DisponibilidadeTelaState();
}

class _DisponibilidadeTelaState extends State<DisponibilidadeTela> {
  // Paleta ClickDrive
  static const Color _bgColor = Color(0xFFFAF8F6);
  static const Color _surfaceColor = Color(0xFFFFFFFF);
  static const Color _borderColor = Color(0xFFECE7E2);
  static const Color _dividerColor = Color(0xFFF0ECE7);
  static const Color _mutedSurface = Color(0xFFF2EFEA);
  static const Color _textPrimary = Color(0xFF1F1B1A);
  static const Color _textSecondary = Color(0xFF736C66);
  static const Color _textDisabled = Color(0xFFA8A29C);
  static const Color _primaryRed = Color(0xFFC4434C);
  static const Color _softRedBg = Color(0xFFF9ECEC);
  static const Color _redText = Color(0xFF9F3038);

  bool _modoInstrutor = true;

  final List<_HorarioDia> _dias = [
    _HorarioDia(
      sigla: 'SEG',
      nomeCompleto: 'Segunda-feira',
      horaInicio: '08:00',
      horaFim: '18:00',
    ),
    _HorarioDia(
      sigla: 'TER',
      nomeCompleto: 'Terça-feira',
      horaInicio: '08:00',
      horaFim: '18:00',
    ),
    _HorarioDia(
      sigla: 'QUA',
      nomeCompleto: 'Quarta-feira',
      horaInicio: '08:00',
      horaFim: '18:00',
    ),
    _HorarioDia(
      sigla: 'QUI',
      nomeCompleto: 'Quinta-feira',
      horaInicio: '08:00',
      horaFim: '18:00',
    ),
    _HorarioDia(
      sigla: 'SEX',
      nomeCompleto: 'Sexta-feira',
      horaInicio: '08:00',
      horaFim: '18:00',
    ),
    _HorarioDia(
      sigla: 'SÁB',
      nomeCompleto: 'Sábado',
      horaInicio: '08:00',
      horaFim: '18:00',
    ),
    _HorarioDia(
      sigla: 'DOM',
      nomeCompleto: 'Domingo',
    ),
  ];

  // Conta aulas solicitadas ou confirmadas no dia a partir do AulasMock
  int _aulasMarcadasNoDia(String sigla) {
    return AulasMock.lista
        .where(
          (a) =>
              a.diaSemana == sigla &&
              (a.status == StatusAulaUI.solicitada ||
                  a.status == StatusAulaUI.confirmada),
        )
        .length;
  }

  void _abrirSeletorPerfil() {
    showModalBottomSheet(
      context: context,
      backgroundColor: _surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Visualizar como',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: _textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.directions_car_outlined,
                  color: _primaryRed,
                ),
                title: const Text('Instrutor (cadastrar e editar horários)'),
                trailing: _modoInstrutor
                    ? const Icon(Icons.check_circle, color: _primaryRed)
                    : null,
                onTap: () {
                  setState(() => _modoInstrutor = true);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.person_outline, color: _primaryRed),
                title: const Text('Aluno (somente visualização)'),
                trailing: !_modoInstrutor
                    ? const Icon(Icons.check_circle, color: _primaryRed)
                    : null,
                onTap: () {
                  setState(() => _modoInstrutor = false);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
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

  void _abrirModalHorario({_HorarioDia? diaInicial}) {
    final formKey = GlobalKey<FormState>();
    _HorarioDia diaSelecionado = diaInicial ??
        _dias.firstWhere(
          (d) => !d.temHorario,
          orElse: () => _dias.first,
        );

    final inicioController = TextEditingController(
      text: diaSelecionado.horaInicio ?? '08:00',
    );
    final fimController = TextEditingController(
      text: diaSelecionado.horaFim ?? '18:00',
    );

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final editando = diaSelecionado.temHorario;

            return AlertDialog(
              backgroundColor: _surfaceColor,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: _borderColor),
              ),
              title: Text(
                editando
                    ? 'Editar ${diaSelecionado.nomeCompleto}'
                    : 'Cadastrar horário',
                style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 19,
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
                      if (diaInicial == null) ...[
                        _buildCampoLabel('DIA DA SEMANA'),
                        DropdownButtonFormField<_HorarioDia>(
                          value: diaSelecionado,
                          decoration: _inputDecoration(''),
                          dropdownColor: _surfaceColor,
                          items: _dias
                              .where((d) => _aulasMarcadasNoDia(d.sigla) == 0)
                              .map(
                                (d) => DropdownMenuItem(
                                  value: d,
                                  child: Text(
                                    '${d.sigla} · ${d.nomeCompleto}',
                                    style: const TextStyle(color: _textPrimary),
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (novoDia) {
                            if (novoDia != null) {
                              setDialogState(() {
                                diaSelecionado = novoDia;
                                inicioController.text =
                                    novoDia.horaInicio ?? '08:00';
                                fimController.text = novoDia.horaFim ?? '18:00';
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      _buildCampoLabel('HORA DE INÍCIO'),
                      TextFormField(
                        controller: inicioController,
                        decoration: _inputDecoration('Ex: 08:00'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe a hora de início'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _buildCampoLabel('HORA DE TÉRMINO'),
                      TextFormField(
                        controller: fimController,
                        decoration: _inputDecoration('Ex: 18:00'),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Informe a hora de término'
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
              actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              actions: [
                if (editando)
                  TextButton(
                    onPressed: () {
                      setState(() {
                        diaSelecionado.horaInicio = null;
                        diaSelecionado.horaFim = null;
                      });
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Horário de ${diaSelecionado.nomeCompleto} removido.',
                          ),
                        ),
                      );
                    },
                    style: TextButton.styleFrom(foregroundColor: _redText),
                    child: const Text('Remover'),
                  ),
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
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      setState(() {
                        diaSelecionado.horaInicio =
                            inicioController.text.trim();
                        diaSelecionado.horaFim = fimController.text.trim();
                      });
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Horário de ${diaSelecionado.nomeCompleto} salvo!',
                          ),
                        ),
                      );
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
      },
    );
  }

  Widget _buildLinhaDia(_HorarioDia dia) {
    final qtdAulas = _aulasMarcadasNoDia(dia.sigla);
    final protegido = qtdAulas > 0;
    final textoAulas = qtdAulas == 1 ? '1 aula marcada' : '$qtdAulas aulas marcadas';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            child: Text(
              dia.sigla,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: dia.temHorario ? _textPrimary : _textDisabled,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (dia.temHorario)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: _softRedBg,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${dia.horaInicio} – ${dia.horaFim}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _redText,
                      ),
                    ),
                  )
                else
                  const Text(
                    'Sem horários',
                    style: TextStyle(
                      fontSize: 14,
                      color: _textSecondary,
                    ),
                  ),
                if (protegido && dia.temHorario) ...[
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      const Icon(
                        Icons.lock_outline_rounded,
                        size: 14,
                        color: _textSecondary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '$textoAulas · protegido',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (_modoInstrutor) ...[
            if (dia.temHorario)
              IconButton(
                onPressed: protegido
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Este dia possui aulas marcadas e está protegido contra edição.',
                            ),
                          ),
                        );
                      }
                    : () => _abrirModalHorario(diaInicial: dia),
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: protegido ? const Color(0xFFC9C3BC) : _textSecondary,
                ),
                tooltip: protegido ? 'Dia protegido' : 'Editar horário',
              )
            else
              IconButton(
                onPressed: () => _abrirModalHorario(diaInicial: dia),
                icon: const Icon(
                  Icons.add,
                  size: 22,
                  color: _primaryRed,
                ),
                tooltip: 'Adicionar horário',
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Cabeçalho igual à captura
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _modoInstrutor
                            ? 'Meus horários'
                            : 'Horários disponíveis',
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: _textPrimary,
                          letterSpacing: -0.4,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Repetem toda semana · aulas de 1 hora',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                // Botão para alternar entre Instrutor e Aluno
                GestureDetector(
                  onTap: _abrirSeletorPerfil,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _surfaceColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderColor),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      size: 20,
                      color: _textPrimary,
                    ),
                  ),
                ),
                if (_modoInstrutor) ...[
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: () => _abrirModalHorario(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _primaryRed,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.add,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // Cartão único agrupado de SEG a DOM
            Container(
              decoration: BoxDecoration(
                color: _surfaceColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _borderColor),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromRGBO(0, 0, 0, 0.03),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  for (int i = 0; i < _dias.length; i++) ...[
                    _buildLinhaDia(_dias[i]),
                    if (i < _dias.length - 1)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Divider(height: 1, color: _dividerColor),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Caixa informativa inferior
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _mutedSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 19,
                    color: _textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _modoInstrutor
                          ? 'Dias com aula solicitada ou confirmada ficam protegidos até você responder ou a aula acontecer.'
                          : 'Estes são os horários semanais de atendimento do instrutor. Para reservar uma aula, acesse a aba Aulas.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: _textSecondary,
                        height: 1.45,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}