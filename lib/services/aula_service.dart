import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/aula.dart';

class AulaService {
  // Troque pelo IP/porta onde a API Spring Boot está rodando
  final String baseUrl = 'http://localhost:8080/aulas';

  // GET: Listar todas as aulas
  Future<List<Aula>> fetchAulas() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((item) => Aula.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Falha ao carregar aulas. Status: ${response.statusCode}');
    }
  }

  // POST: Agendar uma nova aula
  Future<Aula> createAula(Aula aula) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(aula.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Aula.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    } else {
      throw Exception('Falha ao agendar aula. Status: ${response.statusCode}');
    }
  }

  // DELETE: Remover/cancelar uma aula
  Future<void> deleteAula(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Falha ao remover aula. Status: ${response.statusCode}');
    }
  }
}