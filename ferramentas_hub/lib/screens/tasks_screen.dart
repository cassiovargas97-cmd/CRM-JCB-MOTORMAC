import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../providers/tasks_provider.dart';
import '../theme/app_theme.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Tarefas e Demandas'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pendentes'),
              Tab(text: 'Concluídas'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _ListaTarefas(mostrarConcluidas: false),
            _ListaTarefas(mostrarConcluidas: true),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton(
            onPressed: () => _abrirFormularioTarefa(context),
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}

Future<void> _abrirFormularioTarefa(
  BuildContext context, {
  TaskItem? tarefa,
}) async {
  final tituloController = TextEditingController(text: tarefa?.titulo);
  final descricaoController = TextEditingController(text: tarefa?.descricao);
  DateTime? prazoEscolhido = tarefa?.prazo;
  TaskPriority prioridadeEscolhida = tarefa?.prioridade ?? TaskPriority.media;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tarefa == null ? 'Nova tarefa' : 'Editar tarefa',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: tituloController,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Título'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descricaoController,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Descrição (opcional)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Prioridade',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  SegmentedButton<TaskPriority>(
                    segments: const [
                      ButtonSegment(
                        value: TaskPriority.baixa,
                        label: Text('Baixa'),
                      ),
                      ButtonSegment(
                        value: TaskPriority.media,
                        label: Text('Média'),
                      ),
                      ButtonSegment(
                        value: TaskPriority.alta,
                        label: Text('Alta'),
                      ),
                    ],
                    selected: {prioridadeEscolhida},
                    onSelectionChanged: (selecao) {
                      setModalState(() => prioridadeEscolhida = selecao.first);
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.event_outlined),
                    title: Text(
                      prazoEscolhido == null
                          ? 'Definir prazo (opcional)'
                          : DateFormat(
                              "d 'de' MMMM 'de' y",
                              'pt_BR',
                            ).format(prazoEscolhido!),
                    ),
                    trailing: prazoEscolhido != null
                        ? IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () =>
                                setModalState(() => prazoEscolhido = null),
                          )
                        : null,
                    onTap: () async {
                      final escolhida = await showDatePicker(
                        context: context,
                        initialDate: prazoEscolhido ?? DateTime.now(),
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (escolhida != null) {
                        setModalState(() => prazoEscolhido = escolhida);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final titulo = tituloController.text.trim();
                        if (titulo.isEmpty) return;
                        final provider = context.read<TasksProvider>();
                        if (tarefa == null) {
                          provider.adicionar(
                            titulo: titulo,
                            descricao: descricaoController.text.trim(),
                            prazo: prazoEscolhido,
                            prioridade: prioridadeEscolhida,
                          );
                        } else {
                          provider.atualizar(
                            tarefa.copyWith(
                              titulo: titulo,
                              descricao: descricaoController.text.trim(),
                              prazo: prazoEscolhido,
                              clearPrazo: prazoEscolhido == null,
                              prioridade: prioridadeEscolhida,
                            ),
                          );
                        }
                        Navigator.pop(context);
                      },
                      child: Text(tarefa == null ? 'Adicionar' : 'Salvar'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      );
    },
  );
}

class _ListaTarefas extends StatelessWidget {
  final bool mostrarConcluidas;
  const _ListaTarefas({required this.mostrarConcluidas});

  Color _corPrioridade(TaskPriority prioridade) {
    switch (prioridade) {
      case TaskPriority.alta:
        return AppTheme.corPerigo;
      case TaskPriority.media:
        return AppTheme.corAlerta;
      case TaskPriority.baixa:
        return AppTheme.corSecundaria;
    }
  }

  String _rotuloPrioridade(TaskPriority prioridade) {
    switch (prioridade) {
      case TaskPriority.alta:
        return 'Alta';
      case TaskPriority.media:
        return 'Média';
      case TaskPriority.baixa:
        return 'Baixa';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TasksProvider>();

    if (provider.carregando) {
      return const Center(child: CircularProgressIndicator());
    }

    final tarefas = mostrarConcluidas
        ? provider.concluidas
        : provider.pendentes;

    if (tarefas.isEmpty) {
      return Center(
        child: Text(
          mostrarConcluidas
              ? 'Nenhuma tarefa concluída ainda.'
              : 'Nenhuma tarefa pendente. 🎉',
          style: TextStyle(color: Colors.grey[600]),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: tarefas.length,
      itemBuilder: (context, index) {
        final tarefa = tarefas[index];
        return Dismissible(
          key: ValueKey(tarefa.id),
          direction: DismissDirection.endToStart,
          background: Container(
            decoration: BoxDecoration(
              color: AppTheme.corPerigo,
              borderRadius: BorderRadius.circular(16),
            ),
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => context.read<TasksProvider>().remover(tarefa.id),
          child: Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              onTap: () => _abrirFormularioTarefa(context, tarefa: tarefa),
              leading: Checkbox(
                value: tarefa.concluida,
                onChanged: (_) =>
                    context.read<TasksProvider>().alternarConcluida(tarefa),
              ),
              title: Text(
                tarefa.titulo,
                style: tarefa.concluida
                    ? const TextStyle(decoration: TextDecoration.lineThrough)
                    : null,
              ),
              subtitle: Text(
                [
                  if (tarefa.prazo != null)
                    DateFormat('dd/MM/y').format(tarefa.prazo!),
                  if (tarefa.descricao.isNotEmpty) tarefa.descricao,
                ].join(' · '),
              ),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _corPrioridade(tarefa.prioridade)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _rotuloPrioridade(tarefa.prioridade),
                  style: TextStyle(
                    color: _corPrioridade(tarefa.prioridade),
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
