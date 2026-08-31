import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/calendar_event.dart';
import '../models/task_item.dart';

class DatabaseService {
  DatabaseService._internal();
  static final DatabaseService instance = DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'ferramentas_hub.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tarefas (
            id TEXT PRIMARY KEY,
            titulo TEXT NOT NULL,
            descricao TEXT,
            prazo TEXT,
            prioridade TEXT NOT NULL,
            concluida INTEGER NOT NULL DEFAULT 0,
            criadaEm TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE eventos (
            id TEXT PRIMARY KEY,
            titulo TEXT NOT NULL,
            descricao TEXT,
            data TEXT NOT NULL,
            horario TEXT
          )
        ''');
      },
    );
  }

  // ---------- Tarefas ----------

  Future<List<TaskItem>> getTarefas() async {
    final db = await database;
    final result = await db.query(
      'tarefas',
      orderBy: 'concluida ASC, prazo ASC, criadaEm DESC',
    );
    return result.map(TaskItem.fromMap).toList();
  }

  Future<void> salvarTarefa(TaskItem tarefa) async {
    final db = await database;
    await db.insert(
      'tarefas',
      tarefa.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> excluirTarefa(String id) async {
    final db = await database;
    await db.delete('tarefas', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Eventos ----------

  Future<List<CalendarEvent>> getEventos() async {
    final db = await database;
    final result = await db.query('eventos', orderBy: 'data ASC, horario ASC');
    return result.map(CalendarEvent.fromMap).toList();
  }

  Future<void> salvarEvento(CalendarEvent evento) async {
    final db = await database;
    await db.insert(
      'eventos',
      evento.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> excluirEvento(String id) async {
    final db = await database;
    await db.delete('eventos', where: 'id = ?', whereArgs: [id]);
  }
}
