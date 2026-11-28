import 'status_aula.dart';

class Aula {
  final int? id;
  final int alunoId;
  final int instrutorId;
  final String dataHora;
  final StatusAula status;

  const Aula({
    this.id,
    required this.alunoId,
    required this.instrutorId,
    required this.dataHora,
    required this.status,
  });

  factory Aula.fromJson(Map<String, dynamic> json) {
    return Aula(
      id: json['id'] as int?,
      alunoId: json['alunoId'] as int,
      instrutorId: json['instrutorId'] as int,
      dataHora: json['dataHora'] as String,
      status: StatusAula.fromString(json['status'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'alunoId': alunoId,
      'instrutorId': instrutorId,
      'dataHora': dataHora,
      'status': status.name.toUpperCase(),
    };
  }
}