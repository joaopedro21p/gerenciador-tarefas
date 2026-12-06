import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/tarefa.dart';

/// Persistência local: guarda a última lista recebida da API
/// para o app abrir mesmo sem conexão.
class CacheService {
  static const _chave = 'tarefas_cache';

  Future<void> salvar(List<Tarefa> tarefas) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chave, jsonEncode(tarefas.map((t) => t.toJson()).toList()));
  }

  Future<List<Tarefa>> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_chave);
    if (texto == null) return [];
    final lista = jsonDecode(texto) as List<dynamic>;
    return lista.map((e) => Tarefa.fromJson(e as Map<String, dynamic>)).toList();
  }
}
