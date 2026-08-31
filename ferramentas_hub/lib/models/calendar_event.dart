class CalendarEvent {
  final String id;
  final String titulo;
  final String descricao;
  final DateTime data;
  final String? horario;

  const CalendarEvent({
    required this.id,
    required this.titulo,
    this.descricao = '',
    required this.data,
    this.horario,
  });

  CalendarEvent copyWith({
    String? titulo,
    String? descricao,
    DateTime? data,
    String? horario,
  }) {
    return CalendarEvent(
      id: id,
      titulo: titulo ?? this.titulo,
      descricao: descricao ?? this.descricao,
      data: data ?? this.data,
      horario: horario ?? this.horario,
    );
  }

  DateTime get dataSemHora => DateTime(data.year, data.month, data.day);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'data': dataSemHora.toIso8601String(),
      'horario': horario,
    };
  }

  factory CalendarEvent.fromMap(Map<String, dynamic> map) {
    return CalendarEvent(
      id: map['id'] as String,
      titulo: map['titulo'] as String,
      descricao: (map['descricao'] as String?) ?? '',
      data: DateTime.parse(map['data'] as String),
      horario: map['horario'] as String?,
    );
  }
}
