import 'package:flutter/foundation.dart';

import '../models/tarefa.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';

class TarefaProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final CacheService _cache = CacheService();

  List<Tarefa> tarefas = [];
  bool carregando = false;
  bool offline = false;
  String? erro;

  int get pendentes => tarefas.where((t) => !t.concluida).length;

  Future<void> carregar() async {
    carregando = true;
    erro = null;
    notifyListeners();
    try {
      tarefas = await _api.listar();
      offline = false;
      await _cache.salvar(tarefas);
    } on ApiException catch (e) {
      // Falhou: usa o que está salvo localmente
      tarefas = await _cache.carregar();
      offline = true;
      erro = e.mensagem;
    }
    carregando = false;
    notifyListeners();
  }

  /// Retorna null em caso de sucesso, ou a mensagem de erro.
  Future<String?> criar(String titulo, String descricao) async {
    try {
      final nova = await _api.criar(Tarefa(titulo: titulo, descricao: descricao));
      tarefas = [nova, ...tarefas];
      await _cache.salvar(tarefas);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    }
  }

  Future<String?> alternar(Tarefa t) async {
    try {
      final atualizada = await _api.atualizar(t.copyWith(concluida: !t.concluida));
      tarefas = tarefas.map((x) => x.id == atualizada.id ? atualizada : x).toList();
      await _cache.salvar(tarefas);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    }
  }

  Future<String?> remover(Tarefa t) async {
    try {
      await _api.remover(t.id!);
      tarefas = tarefas.where((x) => x.id != t.id).toList();
      await _cache.salvar(tarefas);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    }
  }
}
