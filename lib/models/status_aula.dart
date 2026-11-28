enum StatusAula {
  agendada,
  concluida,
  cancelada;

  static StatusAula fromString(String value) {
    return StatusAula.values.firstWhere(
      (e) => e.name.toUpperCase() == value.toUpperCase(),
      orElse: () => StatusAula.agendada,
    );
  }
}