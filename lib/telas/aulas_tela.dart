import 'dart:ui';
import 'package:flutter/material.dart';
import '../dados/aulas_mock.dart';
import 'agenda_instrutor_tela.dart';
import 'aula_detalhe_tela.dart';

class AulasTela extends StatefulWidget {
  const AulasTela({super.key});

  @override
  State<AulasTela> createState() => _AulasTelaState();
}

class _AulasTelaState extends State<AulasTela> {
  static const Color _bgColor = Color(0xFFFAF8F6);
  static const Color _surfaceColor = Color(0xFFFFFFFF);
  static const Color _segmentBg = Color(0xFFEFECE8);
  static const Color _borderColor = Color(0xFFECE7E2);
  static const Color _dividerColor = Color(0xFFF0ECE7);
  static const Color _textPrimary = Color(0xFF1F1B1A);
  static const Color _textSecondary = Color(0xFF736C66);
  static const Color _primaryRed = Color(0xFFC4434C);
  static const Color _softRedBg = Color(0xFFF9ECEC);
  static const Color _redText = Color(0xFF9F3038);

  int _abaSelecionada = 0; // 0 = Próximas, 1 = Histórico
  bool _modoInstrutor = false;

  bool _isHistorico(StatusAulaUI status) {
    return status == StatusAulaUI.concluida ||
        status == StatusAulaUI.cancelada ||
        status == StatusAulaUI.recusada;
  }

  Future<void> _abrirDetalhes(AulaItem aula) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AulaDetalheTela(
          aula: aula,
          modoInstrutor: _modoInstrutor,
        ),
      ),
    );
    setState(() {});
  }

  Future<void> _abrirAgenda() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const AgendaInstrutorTela(),
      ),
    );
    setState(() {});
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
                leading: const Icon(Icons.person_outline, color: _primaryRed),
                title: const Text('Aluno'),
                trailing: !_modoInstrutor
                    ? const Icon(Icons.check_circle, color: _primaryRed)
                    : null,
                onTap: () {
                  setState(() => _modoInstrutor = false);
                  Navigator.pop(ctx);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.directions_car_outlined,
                  color: _primaryRed,
                ),
                title: const Text('Instrutor (aceitar ou recusar aulas)'),
                trailing: _modoInstrutor
                    ? const Icon(Icons.check_circle, color: _primaryRed)
                    : null,
                onTap: () {
                  setState(() => _modoInstrutor = true);
                  Navigator.pop(ctx);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildControleSegmentado(int qtdProximas, int qtdHistorico) {
    Widget buildAba(String texto, int indice) {
      final ativa = _abaSelecionada == indice;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _abaSelecionada = indice),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: ativa ? _surfaceColor : Colors.transparent,
              borderRadius: BorderRadius.circular(11),
              boxShadow: ativa
                  ? const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.05),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              texto,
              style: TextStyle(
                fontSize: 14,
                fontWeight: ativa ? FontWeight.w700 : FontWeight.w500,
                color: ativa ? _textPrimary : _textSecondary,
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _segmentBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          buildAba('Próximas · $qtdProximas', 0),
          buildAba('Histórico · $qtdHistorico', 1),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(StatusAulaUI status) {
    late Color bg;
    late Color fg;
    late String texto;

    switch (status) {
      case StatusAulaUI.confirmada:
        bg = const Color(0xFFEBF3FE);
        fg = const Color(0xFF2563EB);
        texto = 'Confirmada';
      case StatusAulaUI.solicitada:
        bg = const Color(0xFFFEF3DC);
        fg = const Color(0xFFB45309);
        texto = 'Solicitada';
      case StatusAulaUI.concluida:
        bg = const Color(0xFFE6F4EA);
        fg = const Color(0xFF137333);
        texto = 'Concluída';
      case StatusAulaUI.recusada:
        bg = const Color(0xFFFDF2F2);
        fg = _redText;
        texto = 'Recusada';
      case StatusAulaUI.cancelada:
        bg = const Color(0xFFFDF2F2);
        fg = _redText;
        texto = 'Cancelada';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            texto,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinhaAula(AulaItem aula) {
    return InkWell(
      onTap: () => _abrirDetalhes(aula),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 56,
              decoration: BoxDecoration(
                color: _softRedBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    aula.diaSemana,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: _redText,
                    ),
                  ),
                  Text(
                    aula.numeroDia,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _redText,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${aula.horarioInicio} · ${aula.instrutor}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Categoria ${aula.categoria} · Praça Central',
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
              color: Color(0xFFA09A94),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardAgendarMais() {
    return CustomPaint(
      painter: _BordaPontilhadaPainter(
        cor: const Color(0xFFDDD6CE),
        raio: 20,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: _softRedBg,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: _primaryRed, size: 24),
            ),
            const SizedBox(height: 16),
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
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.5,
                color: _textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _abrirAgenda,
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryRed,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Agendar aula',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final proximas =
        AulasMock.lista.where((a) => !_isHistorico(a.status)).toList();
    final historico =
        AulasMock.lista.where((a) => _isHistorico(a.status)).toList();
    final exibidas = _abaSelecionada == 0 ? proximas : historico;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _modoInstrutor ? 'Aulas (Instrutor)' : 'Minhas aulas',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: _textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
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
              ],
            ),
            const SizedBox(height: 18),
            _buildControleSegmentado(proximas.length, historico.length),
            const SizedBox(height: 22),
            const Padding(
              padding: EdgeInsets.only(left: 2, bottom: 10),
              child: Text(
                'DEZEMBRO',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _textSecondary,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            if (exibidas.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: _surfaceColor,
                  borderRadius: BorderRadius.circular(20),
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
                    for (int i = 0; i < exibidas.length; i++) ...[
                      _buildLinhaAula(exibidas[i]),
                      if (i < exibidas.length - 1)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          child: Divider(height: 1, color: _dividerColor),
                        ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 20),
            if (!_modoInstrutor) _buildCardAgendarMais(),
          ],
        ),
      ),
    );
  }
}

class _BordaPontilhadaPainter extends CustomPainter {
  final Color cor;
  final double raio;

  _BordaPontilhadaPainter({required this.cor, required this.raio});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = cor
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(raio)),
      );

    for (final PathMetric metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        final fim = (d + 5).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(d, fim), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}