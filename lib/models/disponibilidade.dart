class Disponibilidade {
  final int? id;
  final int instrutorId;
  final String diaSemana;
  final String horaInicio;
  final String horaFim;

  const Disponibilidade({
    this.id,
    required this.instrutorId,
    required this.diaSemana,
    required this.horaInicio,
    required this.horaFim,
  });

  factory Disponibilidade.fromJson(Map<String, dynamic> json) {
    return Disponibilidade(
      id: json['id'] as int?,
      instrutorId: json['instrutorId'] as int,
      diaSemana: json['diaSemana'] as String,
      horaInicio: json['horaInicio'] as String,
      horaFim: json['horaFim'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'instrutorId': instrutorId,
      'diaSemana': diaSemana,
      'horaInicio': horaInicio,
      'horaFim': horaFim,
    };
  }
}