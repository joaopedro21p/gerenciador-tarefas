import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tarefa_provider.dart';

class ListaTarefasScreen extends StatefulWidget {
  const ListaTarefasScreen({super.key});

  @override
  State<ListaTarefasScreen> createState() => _ListaTarefasScreenState();
}

class _ListaTarefasScreenState extends State<ListaTarefasScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TarefaProvider>().carregar();
    });
  }

  void _mostrarErro(String? msg) {
    if (msg == null) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<TarefaProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Tarefas (${p.pendentes} pendentes)'),
        actions: [
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: p.carregando ? null : p.carregar,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/nova'),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          if (p.offline)
            Container(
              width: double.infinity,
              color: Colors.orange.shade100,
              padding: const EdgeInsets.all(8),
              child: Text(
                'Modo offline: ${p.erro ?? ''} Exibindo dados salvos no aparelho.',
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(child: _corpo(p)),
        ],
      ),
    );
  }

  Widget _corpo(TarefaProvider p) {
    if (p.carregando && p.tarefas.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (p.tarefas.isEmpty) {
      return const Center(child: Text('Nenhuma tarefa. Toque em + para criar.'));
    }
    return RefreshIndicator(
      onRefresh: p.carregar,
      child: ListView.builder(
        itemCount: p.tarefas.length,
        itemBuilder: (context, i) {
          final t = p.tarefas[i];
          return Dismissible(
            key: ValueKey(t.id),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 16),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (_) async {
              final erro = await p.remover(t);
              _mostrarErro(erro);
              return false; // a lista já é atualizada pelo provider
            },
            child: ListTile(
              leading: Checkbox(
                value: t.concluida,
                onChanged: (_) async => _mostrarErro(await p.alternar(t)),
              ),
              title: Text(
                t.titulo,
                style: TextStyle(
                  decoration: t.concluida ? TextDecoration.lineThrough : null,
                ),
              ),
              subtitle: t.descricao.isEmpty ? null : Text(t.descricao),
            ),
          );
        },
      ),
    );
  }
}
