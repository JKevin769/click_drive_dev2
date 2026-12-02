enum StatusAulaUI { solicitada, confirmada, concluida, recusada, cancelada }

class AulaItem {
  final int id;
  final String diaSemana;
  final String numeroDia;
  final String dataCompleta;
  final String horarioInicio;
  final String horarioFim;
  final String instrutor;
  final String iniciaisInstrutor;
  final String local;
  final String categoria;
  final String valor;
  StatusAulaUI status;

  AulaItem({
    required this.id,
    required this.diaSemana,
    required this.numeroDia,
    required this.dataCompleta,
    required this.horarioInicio,
    required this.horarioFim,
    required this.instrutor,
    required this.iniciaisInstrutor,
    required this.local,
    required this.categoria,
    required this.valor,
    required this.status,
  });
}

class AulasMock {
  static int _proximoId = 5;

  static final List<AulaItem> lista = [
    AulaItem(
      id: 1,
      diaSemana: 'TER',
      numeroDia: '1',
      dataCompleta: 'Ter, 1 de dezembro',
      horarioInicio: '09:00',
      horarioFim: '10:00',
      instrutor: 'Carlos Eduardo',
      iniciaisInstrutor: 'CE',
      local: 'Entrada principal da Praça Central',
      categoria: 'B',
      valor: 'R\$ 95,00',
      status: StatusAulaUI.solicitada,
    ),
    AulaItem(
      id: 2,
      diaSemana: 'TER',
      numeroDia: '1',
      dataCompleta: 'Ter, 1 de dezembro',
      horarioInicio: '11:00',
      horarioFim: '12:00',
      instrutor: 'Carlos Eduardo',
      iniciaisInstrutor: 'CE',
      local: 'Entrada principal da Praça Central',
      categoria: 'B',
      valor: 'R\$ 95,00',
      status: StatusAulaUI.confirmada,
    ),
    AulaItem(
      id: 3,
      diaSemana: 'SEX',
      numeroDia: '27',
      dataCompleta: 'Sex, 27 de novembro',
      horarioInicio: '14:00',
      horarioFim: '15:00',
      instrutor: 'Carlos Eduardo',
      iniciaisInstrutor: 'CE',
      local: 'Entrada principal da Praça Central',
      categoria: 'B',
      valor: 'R\$ 95,00',
      status: StatusAulaUI.concluida,
    ),
    AulaItem(
      id: 4,
      diaSemana: 'QUA',
      numeroDia: '25',
      dataCompleta: 'Qua, 25 de novembro',
      horarioInicio: '10:00',
      horarioFim: '11:00',
      instrutor: 'Carlos Eduardo',
      iniciaisInstrutor: 'CE',
      local: 'Entrada principal da Praça Central',
      categoria: 'B',
      valor: 'R\$ 95,00',
      status: StatusAulaUI.cancelada,
    ),
  ];

  static AulaItem adicionar({
    required String diaSemana,
    required String numeroDia,
    required String dataCompleta,
    required String horarioInicio,
    required String horarioFim,
  }) {
    final nova = AulaItem(
      id: _proximoId++,
      diaSemana: diaSemana,
      numeroDia: numeroDia,
      dataCompleta: dataCompleta,
      horarioInicio: horarioInicio,
      horarioFim: horarioFim,
      instrutor: 'Carlos Eduardo',
      iniciaisInstrutor: 'CE',
      local: 'Entrada principal da Praça Central',
      categoria: 'B',
      valor: 'R\$ 95,00',
      status: StatusAulaUI.solicitada,
    );
    lista.insert(0, nova);
    return nova;
  }
}