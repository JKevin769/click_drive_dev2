enum StatusAula {
  solicitada,
  confirmada,
  recusada,
  concluida,
  cancelada;

  static StatusAula fromString(String value) {
    final normalizado = value.trim().toUpperCase();
    // Compatibilidade caso a API ainda retorne "AGENDADA"
    if (normalizado == 'AGENDADA') return StatusAula.solicitada;

    return StatusAula.values.firstWhere(
      (e) => e.name.toUpperCase() == normalizado,
      orElse: () => StatusAula.solicitada,
    );
  }
}