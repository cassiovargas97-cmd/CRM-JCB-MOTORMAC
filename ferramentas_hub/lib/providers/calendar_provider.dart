import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/calendar_event.dart';
import '../services/database_service.dart';

class CalendarProvider extends ChangeNotifier {
  final _db = DatabaseService.instance;
  final _uuid = const Uuid();

  List<CalendarEvent> _eventos = [];
  bool carregando = true;

  List<CalendarEvent> get eventos => _eventos;

  Map<DateTime, List<CalendarEvent>> get eventosPorDia {
    final mapa = <DateTime, List<CalendarEvent>>{};
    for (final evento in _eventos) {
      mapa.putIfAbsent(evento.dataSemHora, () => []).add(evento);
    }
    return mapa;
  }

  List<CalendarEvent> eventosDoDia(DateTime dia) {
    final chave = DateTime(dia.year, dia.month, dia.day);
    return eventosPorDia[chave] ?? [];
  }

  List<CalendarEvent> get proximosEventos {
    final hoje = DateTime.now();
    final hojeSemHora = DateTime(hoje.year, hoje.month, hoje.day);
    final futuros =
        _eventos.where((e) => !e.dataSemHora.isBefore(hojeSemHora)).toList()
          ..sort((a, b) => a.data.compareTo(b.data));
    return futuros;
  }

  Future<void> carregar() async {
    carregando = true;
    notifyListeners();
    _eventos = await _db.getEventos();
    carregando = false;
    notifyListeners();
  }

  Future<void> adicionar({
    required String titulo,
    String descricao = '',
    required DateTime data,
    String? horario,
  }) async {
    final evento = CalendarEvent(
      id: _uuid.v4(),
      titulo: titulo,
      descricao: descricao,
      data: data,
      horario: horario,
    );
    await _db.salvarEvento(evento);
    await carregar();
  }

  Future<void> atualizar(CalendarEvent evento) async {
    await _db.salvarEvento(evento);
    await carregar();
  }

  Future<void> remover(String id) async {
    await _db.excluirEvento(id);
    await carregar();
  }
}
