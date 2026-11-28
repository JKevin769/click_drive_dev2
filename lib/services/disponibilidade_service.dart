import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/disponibilidade.dart';

class DisponibilidadeService {
  // Use 10.0.2.2 no lugar de localhost se testar no emulador Android
  final String baseUrl = 'http://localhost:8080/disponibilidades';

  // GET: Listar todas as disponibilidades
  Future<List<Disponibilidade>> fetchDisponibilidades() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((item) => Disponibilidade.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception(
        'Falha ao carregar disponibilidades. Status: ${response.statusCode}',
      );
    }
  }

  // POST: Cadastrar nova disponibilidade
  Future<Disponibilidade> createDisponibilidade(Disponibilidade disp) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(disp.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Disponibilidade.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    } else {
      throw Exception(
        'Falha ao cadastrar disponibilidade. Status: ${response.statusCode}',
      );
    }
  }

  // DELETE: Remover disponibilidade
  Future<void> deleteDisponibilidade(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Falha ao remover disponibilidade. Status: ${response.statusCode}',
      );
    }
  }
}