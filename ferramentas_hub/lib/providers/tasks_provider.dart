import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/task_item.dart';
import '../services/database_service.dart';

class TasksProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;
  final _uuid = const Uuid();

  List<TaskItem> _tarefas = [];
  bool carregando = true;

  List<TaskItem> get tarefas => _tarefas;

  List<TaskItem> get pendentes => _tarefas.where((t) => !t.concluida).toList();

  List<TaskItem> get concluidas => _tarefas.where((t) => t.concluida).toList();

  List<TaskItem> get vencendoHoje {
    final hoje = DateTime.now();
    return pendentes.where((t) {
      if (t.prazo == null) return false;
      return t.prazo!.year == hoje.year &&
          t.prazo!.month == hoje.month &&
          t.prazo!.day == hoje.day;
    }).toList();
  }

  Future<void> carregar() async {
    carregando = true;
    notifyListeners();
    _tarefas = await _db.getTarefas();
    carregando = false;
    notifyListeners();
  }

  Future<void> adicionar({
    required String titulo,
    String descricao = '',
    DateTime? prazo,
    TaskPriority prioridade = TaskPriority.media,
  }) async {
    final tarefa = TaskItem(
      id: _uuid.v4(),
      titulo: titulo,
      descricao: descricao,
      prazo: prazo,
      prioridade: prioridade,
      criadaEm: DateTime.now(),
    );
    await _db.salvarTarefa(tarefa);
    await carregar();
  }

  Future<void> atualizar(TaskItem tarefa) async {
    await _db.salvarTarefa(tarefa);
    await carregar();
  }

  Future<void> alternarConcluida(TaskItem tarefa) async {
    await _db.salvarTarefa(tarefa.copyWith(concluida: !tarefa.concluida));
    await carregar();
  }

  Future<void> remover(String id) async {
    await _db.excluirTarefa(id);
    await carregar();
  }
}
