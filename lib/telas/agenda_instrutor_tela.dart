import 'package:flutter/material.dart';
import '../dados/aulas_mock.dart';
import 'aula_detalhe_tela.dart';

class AgendaInstrutorTela extends StatefulWidget {
  const AgendaInstrutorTela({super.key});

  @override
  State<AgendaInstrutorTela> createState() => _AgendaInstrutorTelaState();
}

class _AgendaInstrutorTelaState extends State<AgendaInstrutorTela> {
  static const Color _bgColor = Color(0xFFFAF8F6);
  static const Color _surfaceColor = Color(0xFFFFFFFF);
  static const Color _borderColor = Color(0xFFECE7E2);
  static const Color _mutedSurface = Color(0xFFF2EFEA);
  static const Color _textPrimary = Color(0xFF1F1B1A);
  static const Color _textSecondary = Color(0xFF736C66);
  static const Color _textDisabled = Color(0xFFB3ACA6);
  static const Color _primaryRed = Color(0xFFC4434C);
  static const Color _softRedBg = Color(0xFFFDF2F2);

  final List<
      ({
        String sigla,
        String dia,
        String resumo,
        String completo,
        bool ativo,
      })> _dias = const [
    (
      sigla: 'SEG',
      dia: '30',
      resumo: 'Seg, 30 de nov',
      completo: 'Seg, 30 de novembro',
      ativo: true,
    ),
    (
      sigla: 'TER',
      dia: '1',
      resumo: 'Ter, 1 de dez',
      completo: 'Ter, 1 de dezembro',
      ativo: true,
    ),
    (
      sigla: 'QUA',
      dia: '2',
      resumo: 'Qua, 2 de dez',
      completo: 'Qua, 2 de dezembro',
      ativo: true,
    ),
    (
      sigla: 'QUI',
      dia: '3',
      resumo: 'Qui, 3 de dez',
      completo: 'Qui, 3 de dezembro',
      ativo: true,
    ),
    (
      sigla: 'SEX',
      dia: '4',
      resumo: 'Sex, 4 de dez',
      completo: 'Sex, 4 de dezembro',
      ativo: true,
    ),
    (
      sigla: 'SÁB',
      dia: '5',
      resumo: 'Sáb, 5 de dez',
      completo: 'Sáb, 5 de dezembro',
      ativo: true,
    ),
    (
      sigla: 'DOM',
      dia: '6',
      resumo: 'Dom, 6 de dez',
      completo: 'Dom, 6 de dezembro',
      ativo: false,
    ),
  ];

  final List<String> _manha = const ['08:00', '09:00', '10:00', '11:00'];
  final List<String> _tarde = const [
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
  ];

  int _diaSelecionado = 1;
  String? _horarioSelecionado = '10:00';

  bool _estaOcupado(String hora) {
    final dia = _dias[_diaSelecionado];
    return AulasMock.lista.any(
      (a) =>
          a.numeroDia == dia.dia &&
          a.horarioInicio == hora &&
          (a.status == StatusAulaUI.solicitada ||
              a.status == StatusAulaUI.confirmada),
    );
  }

  String _calcularFim(String inicio) {
    final h = int.parse(inicio.split(':')[0]) + 1;
    return '${h.toString().padLeft(2, '0')}:00';
  }

  void _continuar() {
    if (_horarioSelecionado == null) return;
    final dia = _dias[_diaSelecionado];
    final novaAula = AulasMock.adicionar(
      diaSemana: dia.sigla,
      numeroDia: dia.dia,
      dataCompleta: dia.completo,
      horarioInicio: _horarioSelecionado!,
      horarioFim: _calcularFim(_horarioSelecionado!),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => AulaDetalheTela(aula: novaAula),
      ),
    );
  }

  Widget _buildGrade(List<String> horarios) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: horarios.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 8,
        childAspectRatio: 1.85,
      ),
      itemBuilder: (context, i) {
        final hora = horarios[i];
        final ocupado = _estaOcupado(hora);
        final selecionado = _horarioSelecionado == hora && !ocupado;

        return GestureDetector(
          onTap: ocupado
              ? null
              : () => setState(() => _horarioSelecionado = hora),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ocupado
                  ? _mutedSurface
                  : selecionado
                      ? _softRedBg
                      : _surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: ocupado
                    ? Colors.transparent
                    : selecionado
                        ? _primaryRed
                        : _borderColor,
                width: selecionado ? 1.4 : 1,
              ),
            ),
            child: Text(
              hora,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selecionado ? FontWeight.w700 : FontWeight.w600,
                color: ocupado
                    ? _textDisabled
                    : selecionado
                        ? _primaryRed
                        : _textPrimary,
                decoration: ocupado ? TextDecoration.lineThrough : null,
                decorationColor: _textDisabled,
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final diaAtual = _dias[_diaSelecionado];
    final livres = [..._manha, ..._tarde].where((h) => !_estaOcupado(h)).length;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).pop(),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _surfaceColor,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _borderColor),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      size: 20,
                      color: _textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                const Text(
                  'Agendar aula',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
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
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: Color(0xFFEBF3FE),
                    child: Text(
                      'CE',
                      style: TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Carlos Eduardo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: _textPrimary,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Categoria B · aula de 1 hora',
                          style: TextStyle(fontSize: 13, color: _textSecondary),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'R\$ 95',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: _textPrimary,
                        ),
                      ),
                      Text(
                        'por aula',
                        style: TextStyle(fontSize: 12, color: _textSecondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Dezembro 2026',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: _surfaceColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _borderColor),
                  ),
                  child: const Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: _textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: List.generate(_dias.length, (i) {
                final item = _dias[i];
                final selecionado = _diaSelecionado == i;
                return Expanded(
                  child: GestureDetector(
                    onTap: item.ativo
                        ? () => setState(() {
                              _diaSelecionado = i;
                              if (_horarioSelecionado != null &&
                                  _estaOcupado(_horarioSelecionado!)) {
                                _horarioSelecionado = null;
                              }
                            })
                        : null,
                    child: Container(
                      margin: EdgeInsets.only(right: i < _dias.length - 1 ? 6 : 0),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selecionado
                            ? _primaryRed
                            : item.ativo
                                ? _surfaceColor
                                : _bgColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selecionado
                              ? _primaryRed
                              : item.ativo
                                  ? _borderColor
                                  : Colors.transparent,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            item.sigla,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: selecionado
                                  ? Colors.white70
                                  : item.ativo
                                      ? _textSecondary
                                      : _textDisabled,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.dia,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: selecionado
                                  ? Colors.white
                                  : item.ativo
                                      ? _textPrimary
                                      : _textDisabled,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'MANHÃ',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _textSecondary,
                    letterSpacing: 0.6,
                  ),
                ),
                Text(
                  '$livres horários livres no dia',
                  style: const TextStyle(fontSize: 12, color: _textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _buildGrade(_manha),
            const SizedBox(height: 20),
            const Text(
              'TARDE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: _textSecondary,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 10),
            _buildGrade(_tarde),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _mutedSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 19, color: _textSecondary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'O horário fica reservado até o instrutor confirmar. Você pode cancelar com 12 horas de antecedência.',
                      style: TextStyle(
                        fontSize: 13,
                        color: _textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
        decoration: const BoxDecoration(
          color: _surfaceColor,
          border: Border(top: BorderSide(color: _borderColor, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _horarioSelecionado != null
                          ? '${diaAtual.resumo} · $_horarioSelecionado'
                          : 'Selecione um horário',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '1 hora · R\$ 95,00',
                      style: TextStyle(fontSize: 13, color: _textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: _horarioSelecionado == null ? null : _continuar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryRed,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _borderColor,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Continuar',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}