import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/aula.dart';
import '../models/status_aula.dart';

class AulaService {
  final String baseUrl = 'http://localhost:8080/aulas';

  Future<List<Aula>> fetchAulas() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((item) => Aula.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Falha ao carregar aulas. Status: ${response.statusCode}');
  }

  Future<Aula> createAula(Aula aula) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(aula.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Aula.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Falha ao agendar aula. Status: ${response.statusCode}');
  }

  // Novo: usado para Aceitar (RF13), Recusar (RF13) e Cancelar (RF19)
  Future<Aula> atualizarStatus(Aula aula, StatusAula novoStatus) async {
    if (aula.id == null) {
      throw Exception('ID da aula não informado.');
    }

    final aulaAtualizada = Aula(
      id: aula.id,
      alunoId: aula.alunoId,
      instrutorId: aula.instrutorId,
      dataHora: aula.dataHora,
      status: novoStatus,
    );

    final response = await http.put(
      Uri.parse('$baseUrl/${aula.id}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(aulaAtualizada.toJson()),
    );

    if (response.statusCode == 200) {
      return Aula.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception('Falha ao atualizar status. Status: ${response.statusCode}');
  }

  Future<void> deleteAula(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Falha ao remover aula. Status: ${response.statusCode}');
    }
  }
}