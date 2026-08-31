enum TaskPriority { baixa, media, alta }

TaskPriority taskPriorityFromString(String value) {
  return TaskPriority.values.firstWhere(
    (p) => p.name == value,
    orElse: () => TaskPriority.media,
  );
}

class TaskItem {
  final String id;
  final String titulo;
  final String descricao;
  final DateTime? prazo;
  final TaskPriority prioridade;
  final bool concluida;
  final DateTime criadaEm;

  const TaskItem({
    required this.id,
    required this.titulo,
    this.descricao = '',
    this.prazo,
    this.prioridade = TaskPriority.media,
    this.concluida = false,
    required this.criadaEm,
  });

  TaskItem copyWith({
    String? titulo,
    String? descricao,
    DateTime? prazo,
    bool clearPrazo = false,
    TaskPriority? prioridade,
    bool? concluida,
  }) {
    return TaskItem(
      id: id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      prazo: clearPrazo ? null : (prazo ?? this.prazo),
      prioridade: prioridade ?? this.prioridade,
      concluida: concluida ?? this.concluida,
      criadaEm: criadaEm,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'prazo': prazo?.toIso8601String(),
      'prioridade': prioridade.name,
      'concluida': concluida ? 1 : 0,
      'criadaEm': criadaEm.toIso8601String(),
    };
  }

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(
      id: map['id'] as String,
      titulo: map['titulo'] as String,
      descricao: (map['descricao'] as String?) ?? '',
      prazo: map['prazo'] != null
          ? DateTime.parse(map['prazo'] as String)
          : null,
      prioridade: taskPriorityFromString(
        map['prioridade'] as String? ?? 'media',
      ),
      concluida: (map['concluida'] as int? ?? 0) == 1,
      criadaEm: DateTime.parse(map['criadaEm'] as String),
    );
  }
}
