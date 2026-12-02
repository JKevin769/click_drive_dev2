import 'package:flutter/material.dart';
import '../dados/aulas_mock.dart';
import 'aula_detalhe_tela.dart';
class AulaDetalheTela extends StatefulWidget {
  final AulaItem aula;
  final bool modoInstrutor;

  const AulaDetalheTela({
    super.key,
    required this.aula,
    this.modoInstrutor = false,
  });

  @override
  State<AulaDetalheTela> createState() => _AulaDetalheTelaState();
}

class _AulaDetalheTelaState extends State<AulaDetalheTela> {
  static const Color _bgColor = Color(0xFFFAF8F6);
  static const Color _surfaceColor = Color(0xFFFFFFFF);
  static const Color _borderColor = Color(0xFFECE7E2);
  static const Color _textPrimary = Color(0xFF1F1B1A);
  static const Color _textSecondary = Color(0xFF736C66);
  static const Color _primaryRed = Color(0xFFC4434C);
  static const Color _softRedRing = Color(0xFFFBE3E4);
  static const Color _redText = Color(0xFF9F3038);

  void _alterarStatus(StatusAulaUI novoStatus, String aviso) {
    setState(() {
      widget.aula.status = novoStatus;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(aviso)));
  }

  void _confirmarCancelamento() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: _surfaceColor,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: _borderColor),
        ),
        title: const Text(
          'Cancelar aula',
          style: TextStyle(
            color: _textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: const Text(
          'Tem certeza que deseja cancelar esta aula?',
          style: TextStyle(color: _textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(foregroundColor: _textSecondary),
            child: const Text('Voltar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primaryRed,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              _alterarStatus(
                StatusAulaUI.cancelada,
                'Aula cancelada com sucesso.',
              );
            },
            child: const Text('Cancelar aula'),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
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
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepper() {
    final etapa = switch (widget.aula.status) {
      StatusAulaUI.solicitada => 0,
      StatusAulaUI.confirmada => 1,
      StatusAulaUI.concluida => 2,
      _ => -1,
    };
    if (etapa == -1) return const SizedBox.shrink();

    Widget ponto(int idx, String label) {
      final feito = idx <= etapa;
      final atual = idx == etapa;
      return Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: atual ? _softRedRing : Colors.transparent,
            ),
            alignment: Alignment.center,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: feito ? _primaryRed : _surfaceColor,
                border: Border.all(
                  color: feito ? _primaryRed : const Color(0xFFD8D2CB),
                  width: 1.5,
                ),
              ),
              child: feito
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: feito ? FontWeight.w700 : FontWeight.w500,
              color: feito ? _textPrimary : _textSecondary,
            ),
          ),
        ],
      );
    }

    Widget linha(bool ativa) => Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.only(bottom: 22),
            color: ativa ? _primaryRed : const Color(0xFFE5E0DA),
          ),
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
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
      child: Row(
        children: [
          ponto(0, 'Solicitada'),
          linha(etapa >= 1),
          ponto(1, 'Confirmada'),
          linha(etapa >= 2),
          ponto(2, 'Concluída'),
        ],
      ),
    );
  }

  Widget _buildLinha(Widget leading, String label, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          SizedBox(width: 44, child: Center(child: leading)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(fontSize: 13, color: _textSecondary),
                ),
                const SizedBox(height: 2),
                Text(
                  valor,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aula = widget.aula;
    final podeCancelar = !widget.modoInstrutor &&
        (aula.status == StatusAulaUI.solicitada ||
            aula.status == StatusAulaUI.confirmada);
    final podeResponder =
        widget.modoInstrutor && aula.status == StatusAulaUI.solicitada;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                Text(
                  'Aula #${aula.id}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: _textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerLeft,
              child: _buildStatusBadge(aula.status),
            ),
            const SizedBox(height: 12),
            Text(
              aula.dataCompleta,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: _textPrimary,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${aula.horarioInicio} às ${aula.horarioFim} · Aula prática',
              style: const TextStyle(fontSize: 15, color: _textSecondary),
            ),
            const SizedBox(height: 20),
            _buildStepper(),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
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
                  _buildLinha(
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: const Color(0xFFEBF3FE),
                      child: Text(
                        aula.iniciaisInstrutor,
                        style: const TextStyle(
                          color: Color(0xFF2563EB),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    'Instrutor',
                    aula.instrutor,
                  ),
                  const Divider(height: 1, color: Color(0xFFF0ECE7)),
                  _buildLinha(
                    const Icon(
                      Icons.location_on_outlined,
                      color: _primaryRed,
                      size: 22,
                    ),
                    'Local de encontro',
                    aula.local,
                  ),
                  const Divider(height: 1, color: Color(0xFFF0ECE7)),
                  _buildLinha(
                    const Icon(
                      Icons.directions_car_outlined,
                      color: _primaryRed,
                      size: 22,
                    ),
                    'Categoria · duração',
                    '${aula.categoria} · 1 hora',
                  ),
                  const Divider(height: 1, color: Color(0xFFF0ECE7)),
                  _buildLinha(
                    const Icon(
                      Icons.credit_card_outlined,
                      color: _primaryRed,
                      size: 22,
                    ),
                    'Valor da aula',
                    aula.valor,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (!podeCancelar && !podeResponder)
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
              decoration: const BoxDecoration(
                color: _surfaceColor,
                border: Border(top: BorderSide(color: _borderColor, width: 1)),
              ),
              child: SafeArea(
                top: false,
                child: podeResponder
                    ? Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _alterarStatus(
                                StatusAulaUI.recusada,
                                'Aula recusada.',
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _redText,
                                side: const BorderSide(
                                  color: Color(0xFFEABBC0),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Recusar',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _alterarStatus(
                                StatusAulaUI.confirmada,
                                'Aula confirmada!',
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryRed,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Aceitar aula',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: _textSecondary,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Cancelamento gratuito até seg, 30/11 às 23:00',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: _textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: _confirmarCancelamento,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: _redText,
                                side: const BorderSide(
                                  color: Color(0xFFEABBC0),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text(
                                'Cancelar aula',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
    );
  }
}