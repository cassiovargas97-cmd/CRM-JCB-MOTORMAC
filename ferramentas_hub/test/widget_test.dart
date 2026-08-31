// Testes básicos dos modelos de dados do Hub de Ferramentas.
//
// Evitamos montar o app completo aqui porque ele depende de plugins de
// plataforma (sqflite, geolocator, shared_preferences) que exigem canais
// de plataforma não disponíveis no ambiente padrão de testes widget.

import 'package:flutter_test/flutter_test.dart';

import 'package:ferramentas_hub/models/calendar_event.dart';
import 'package:ferramentas_hub/models/task_item.dart';
import 'package:ferramentas_hub/models/weather_data.dart';

void main() {
  group('TaskItem', () {
    test('converte para Map e de volta preservando os dados', () {
      final tarefa = TaskItem(
        id: 'abc-123',
        titulo: 'Ligar para o cliente',
        descricao: 'Confirmar entrega da máquina',
        prazo: DateTime(2026, 9, 5),
        prioridade: TaskPriority.alta,
        concluida: true,
        criadaEm: DateTime(2026, 8, 30),
      );

      final restaurada = TaskItem.fromMap(tarefa.toMap());

      expect(restaurada.id, tarefa.id);
      expect(restaurada.titulo, tarefa.titulo);
      expect(restaurada.descricao, tarefa.descricao);
      expect(restaurada.prazo, tarefa.prazo);
      expect(restaurada.prioridade, TaskPriority.alta);
      expect(restaurada.concluida, isTrue);
    });

    test('copyWith limpa o prazo quando clearPrazo é verdadeiro', () {
      final tarefa = TaskItem(
        id: '1',
        titulo: 'Tarefa',
        prazo: DateTime(2026, 1, 1),
        criadaEm: DateTime(2026, 1, 1),
      );

      final semPrazo = tarefa.copyWith(clearPrazo: true);

      expect(semPrazo.prazo, isNull);
    });
  });

  group('CalendarEvent', () {
    test('normaliza a data removendo o horário', () {
      final evento = CalendarEvent(
        id: '1',
        titulo: 'Visita técnica',
        data: DateTime(2026, 9, 10, 14, 30),
      );

      expect(evento.dataSemHora, DateTime(2026, 9, 10));
    });
  });

  group('WeatherCondition', () {
    test('mapeia código WMO conhecido para descrição em português', () {
      expect(WeatherCondition.fromCode(0).descricao, 'Céu limpo');
      expect(WeatherCondition.fromCode(61).descricao, 'Chuva');
      expect(WeatherCondition.fromCode(95).descricao, 'Trovoadas');
    });

    test('usa descrição padrão para código desconhecido', () {
      expect(WeatherCondition.fromCode(999).descricao, 'Sem informação');
    });
  });
}
