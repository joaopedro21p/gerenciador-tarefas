import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/tarefa.dart';

class ApiException implements Exception {
  final String mensagem;
  ApiException(this.mensagem);
  @override
  String toString() => mensagem;
}

class ApiService {
  // Informe a URL da API ao rodar/compilar:
  //   flutter run -d chrome --dart-define=API_URL=http://localhost:8080
  //   (emulador Android: http://10.0.2.2:8080)
  static const String baseUrl =
      String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');

  static const _timeout = Duration(seconds: 10);
  static final _headers = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri([String path = '']) => Uri.parse('$baseUrl/api/tarefas$path');

  Future<List<Tarefa>> listar() async {
    final resp = await _enviar(() => http.get(_uri()).timeout(_timeout));
    try {
      final lista = jsonDecode(utf8.decode(resp.bodyBytes)) as List<dynamic>;
      return lista.map((e) => Tarefa.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      throw ApiException('Resposta inválida do servidor.');
    }
  }

  Future<Tarefa> criar(Tarefa t) async {
    final resp = await _enviar(() =>
        http.post(_uri(), headers: _headers, body: jsonEncode(t.toJson())).timeout(_timeout));
    return Tarefa.fromJson(jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>);
  }

  Future<Tarefa> atualizar(Tarefa t) async {
    final resp = await _enviar(() =>
        http.put(_uri('/${t.id}'), headers: _headers, body: jsonEncode(t.toJson())).timeout(_timeout));
    return Tarefa.fromJson(jsonDecode(utf8.decode(resp.bodyBytes)) as Map<String, dynamic>);
  }

  Future<void> remover(int id) async {
    await _enviar(() => http.delete(_uri('/$id')).timeout(_timeout));
  }

  Future<http.Response> _enviar(Future<http.Response> Function() req) async {
    try {
      final resp = await req();
      if (resp.statusCode >= 200 && resp.statusCode < 300) return resp;
      if (resp.statusCode == 400) {
        try {
          final erro = jsonDecode(utf8.decode(resp.bodyBytes))['erro'];
          throw ApiException(erro?.toString() ?? 'Dados inválidos.');
        } on ApiException {
          rethrow;
        } catch (_) {
          throw ApiException('Dados inválidos.');
        }
      }
      throw ApiException('Erro do servidor (${resp.statusCode}).');
    } on TimeoutException {
      throw ApiException('Tempo de resposta esgotado. Tente novamente.');
    } on http.ClientException {
      throw ApiException('Sem conexão com o servidor.');
    }
  }
}
