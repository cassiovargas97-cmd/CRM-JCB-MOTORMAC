import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/cliente.dart';
import '../models/visita.dart';
import '../models/lead.dart';
import '../models/proposta.dart';
import '../models/anamnese.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('crm_jcb.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const realType = 'REAL NOT NULL';

    // Tabela Clientes
    await db.execute('''
      CREATE TABLE clientes (
        id $idType,
        nome $textType,
        cnpj $textType,
        segmento $textType,
        telefone TEXT,
        email TEXT,
        endereco TEXT,
        cidade TEXT,
        estado TEXT,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Tabela Leads
    await db.execute('''
      CREATE TABLE leads (
        id $idType,
        nome $textType,
        empresa $textType,
        telefone TEXT,
        email TEXT,
        segmento $textType,
        status $textType,
        origem TEXT,
        valor_estimado REAL,
        observacoes TEXT,
        created_at $textType,
        updated_at $textType
      )
    ''');

    // Tabela Visitas
    await db.execute('''
      CREATE TABLE visitas (
        id $idType,
        cliente_id $intType,
        data $textType,
        hora_inicio TEXT,
        hora_fim TEXT,
        latitude REAL,
        longitude REAL,
        observacoes TEXT,
        created_at $textType,
        FOREIGN KEY (cliente_id) REFERENCES clientes (id) ON DELETE CASCADE
      )
    ''');

    // Tabela Propostas
    await db.execute('''
      CREATE TABLE propostas (
        id $idType,
        cliente_id $intType,
        titulo $textType,
        descricao $textType,
        valor $realType,
        condicoes_pagamento TEXT,
        prazo_entrega TEXT,
        status $textType,
        data_envio TEXT,
        data_validade TEXT,
        observacoes TEXT,
        created_at $textType,
        updated_at $textType,
        FOREIGN KEY (cliente_id) REFERENCES clientes (id) ON DELETE CASCADE
      )
    ''');

    // Tabela Perguntas de Anamnese (formulário dinâmico)
    await db.execute('''
      CREATE TABLE anamnese_perguntas (
        id $idType,
        titulo $textType,
        tipo $textType,
        opcoes TEXT,
        obrigatoria $intType,
        ativa $intType,
        ordem $intType,
        created_at $textType
      )
    ''');

    // Tabela Anamneses preenchidas pelos clientes
    await db.execute('''
      CREATE TABLE anamneses (
        id $idType,
        cliente_id INTEGER,
        nome_cliente $textType,
        telefone_cliente TEXT,
        respostas $textType,
        data_preenchimento $textType,
        FOREIGN KEY (cliente_id) REFERENCES clientes (id) ON DELETE SET NULL
      )
    ''');

    await _seedPerguntasAnamnese(db);
  }

  Future _seedPerguntasAnamnese(Database db) async {
    final perguntasPadrao = [
      PerguntaAnamnese(
        titulo: 'Nome completo',
        tipo: TipoPerguntaAnamnese.texto,
        obrigatoria: true,
        ordem: 0,
      ),
      PerguntaAnamnese(
        titulo: 'Data de nascimento',
        tipo: TipoPerguntaAnamnese.data,
        obrigatoria: true,
        ordem: 1,
      ),
      PerguntaAnamnese(
        titulo: 'Telefone',
        tipo: TipoPerguntaAnamnese.texto,
        obrigatoria: true,
        ordem: 2,
      ),
      PerguntaAnamnese(
        titulo: 'Possui alguma alergia?',
        tipo: TipoPerguntaAnamnese.simNao,
        obrigatoria: true,
        ordem: 3,
      ),
      PerguntaAnamnese(
        titulo: 'Qual(is) alergia(s)?',
        tipo: TipoPerguntaAnamnese.texto,
        obrigatoria: false,
        ordem: 4,
      ),
      PerguntaAnamnese(
        titulo: 'Faz uso de algum medicamento?',
        tipo: TipoPerguntaAnamnese.simNao,
        obrigatoria: true,
        ordem: 5,
      ),
      PerguntaAnamnese(
        titulo: 'Quais medicamentos?',
        tipo: TipoPerguntaAnamnese.texto,
        obrigatoria: false,
        ordem: 6,
      ),
      PerguntaAnamnese(
        titulo: 'Possui alguma doença pré-existente (diabetes, hipertensão, cardiopatia)?',
        tipo: TipoPerguntaAnamnese.simNao,
        obrigatoria: true,
        ordem: 7,
      ),
      PerguntaAnamnese(
        titulo: 'Está gestante ou amamentando?',
        tipo: TipoPerguntaAnamnese.simNao,
        obrigatoria: false,
        ordem: 8,
      ),
      PerguntaAnamnese(
        titulo: 'Já realizou este procedimento antes?',
        tipo: TipoPerguntaAnamnese.simNao,
        obrigatoria: false,
        ordem: 9,
      ),
      PerguntaAnamnese(
        titulo: 'Observações adicionais',
        tipo: TipoPerguntaAnamnese.textoLongo,
        obrigatoria: false,
        ordem: 10,
      ),
    ];

    for (final pergunta in perguntasPadrao) {
      await db.insert('anamnese_perguntas', pergunta.toMap());
    }
  }

  // ==================== CRUD CLIENTES ====================
  Future<int> createCliente(Cliente cliente) async {
    final db = await database;
    return await db.insert('clientes', cliente.toMap());
  }

  Future<List<Cliente>> getAllClientes() async {
    final db = await database;
    final result = await db.query('clientes', orderBy: 'nome ASC');
    return result.map((map) => Cliente.fromMap(map)).toList();
  }

  Future<Cliente?> getCliente(int id) async {
    final db = await database;
    final maps = await db.query('clientes', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) return Cliente.fromMap(maps.first);
    return null;
  }

  Future<List<Cliente>> getClientesBySegmento(String segmento) async {
    final db = await database;
    final result = await db.query(
      'clientes',
      where: 'segmento = ?',
      whereArgs: [segmento],
      orderBy: 'nome ASC',
    );
    return result.map((map) => Cliente.fromMap(map)).toList();
  }

  Future<int> updateCliente(Cliente cliente) async {
    final db = await database;
    return await db.update(
      'clientes',
      cliente.toMap(),
      where: 'id = ?',
      whereArgs: [cliente.id],
    );
  }

  Future<int> deleteCliente(int id) async {
    final db = await database;
    return await db.delete('clientes', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== CRUD LEADS ====================
  Future<int> createLead(Lead lead) async {
    final db = await database;
    return await db.insert('leads', lead.toMap());
  }

  Future<List<Lead>> getAllLeads() async {
    final db = await database;
    final result = await db.query('leads', orderBy: 'created_at DESC');
    return result.map((map) => Lead.fromMap(map)).toList();
  }

  Future<List<Lead>> getLeadsByStatus(String status) async {
    final db = await database;
    final result = await db.query(
      'leads',
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => Lead.fromMap(map)).toList();
  }

  Future<int> updateLead(Lead lead) async {
    final db = await database;
    return await db.update('leads', lead.toMap(), where: 'id = ?', whereArgs: [lead.id]);
  }

  Future<int> deleteLead(int id) async {
    final db = await database;
    return await db.delete('leads', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== CRUD VISITAS ====================
  Future<int> createVisita(Visita visita) async {
    final db = await database;
    return await db.insert('visitas', visita.toMap());
  }

  Future<List<Visita>> getAllVisitas() async {
    final db = await database;
    final result = await db.query('visitas', orderBy: 'data DESC');
    return result.map((map) => Visita.fromMap(map)).toList();
  }

  Future<List<Visita>> getVisitasByCliente(int clienteId) async {
    final db = await database;
    final result = await db.query(
      'visitas',
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      orderBy: 'data DESC',
    );
    return result.map((map) => Visita.fromMap(map)).toList();
  }

  Future<int> deleteVisita(int id) async {
    final db = await database;
    return await db.delete('visitas', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== CRUD PROPOSTAS ====================
  Future<int> createProposta(Proposta proposta) async {
    final db = await database;
    return await db.insert('propostas', proposta.toMap());
  }

  Future<List<Proposta>> getAllPropostas() async {
    final db = await database;
    final result = await db.query('propostas', orderBy: 'created_at DESC');
    return result.map((map) => Proposta.fromMap(map)).toList();
  }

  Future<List<Proposta>> getPropostasByCliente(int clienteId) async {
    final db = await database;
    final result = await db.query(
      'propostas',
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      orderBy: 'created_at DESC',
    );
    return result.map((map) => Proposta.fromMap(map)).toList();
  }

  Future<int> updateProposta(Proposta proposta) async {
    final db = await database;
    return await db.update(
      'propostas',
      proposta.toMap(),
      where: 'id = ?',
      whereArgs: [proposta.id],
    );
  }

  Future<int> deleteProposta(int id) async {
    final db = await database;
    return await db.delete('propostas', where: 'id = ?', whereArgs: [id]);
  }

  // ==================== CRUD PERGUNTAS ANAMNESE ====================
  Future<int> createPerguntaAnamnese(PerguntaAnamnese pergunta) async {
    final db = await database;
    return await db.insert('anamnese_perguntas', pergunta.toMap());
  }

  Future<List<PerguntaAnamnese>> getAllPerguntasAnamnese() async {
    final db = await database;
    final result = await db.query('anamnese_perguntas', orderBy: 'ordem ASC');
    return result.map((map) => PerguntaAnamnese.fromMap(map)).toList();
  }

  Future<List<PerguntaAnamnese>> getPerguntasAnamneseAtivas() async {
    final db = await database;
    final result = await db.query(
      'anamnese_perguntas',
      where: 'ativa = ?',
      whereArgs: [1],
      orderBy: 'ordem ASC',
    );
    return result.map((map) => PerguntaAnamnese.fromMap(map)).toList();
  }

  Future<int> updatePerguntaAnamnese(PerguntaAnamnese pergunta) async {
    final db = await database;
    return await db.update(
      'anamnese_perguntas',
      pergunta.toMap(),
      where: 'id = ?',
      whereArgs: [pergunta.id],
    );
  }

  Future<int> deletePerguntaAnamnese(int id) async {
    final db = await database;
    return await db.delete('anamnese_perguntas', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> reordenarPerguntasAnamnese(List<PerguntaAnamnese> perguntas) async {
    final db = await database;
    final batch = db.batch();
    for (var i = 0; i < perguntas.length; i++) {
      batch.update(
        'anamnese_perguntas',
        {'ordem': i},
        where: 'id = ?',
        whereArgs: [perguntas[i].id],
      );
    }
    await batch.commit(noResult: true);
  }

  // ==================== CRUD ANAMNESES ====================
  Future<int> createAnamnese(Anamnese anamnese) async {
    final db = await database;
    return await db.insert('anamneses', anamnese.toMap());
  }

  Future<List<Anamnese>> getAllAnamneses() async {
    final db = await database;
    final result = await db.query('anamneses', orderBy: 'data_preenchimento DESC');
    return result.map((map) => Anamnese.fromMap(map)).toList();
  }

  Future<List<Anamnese>> getAnamnesesByCliente(int clienteId) async {
    final db = await database;
    final result = await db.query(
      'anamneses',
      where: 'cliente_id = ?',
      whereArgs: [clienteId],
      orderBy: 'data_preenchimento DESC',
    );
    return result.map((map) => Anamnese.fromMap(map)).toList();
  }

  Future<int> deleteAnamnese(int id) async {
    final db = await database;
    return await db.delete('anamneses', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getAnamnesesCount() async {
    final db = await database;
    return Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM anamneses'),
    ) ?? 0;
  }

  // ==================== ESTATÍSTICAS ====================
  Future<Map<String, int>> getClientesStats() async {
    final db = await database;
    final total = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM clientes'),
    ) ?? 0;
    final construcao = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM clientes WHERE segmento = 'construcao'"),
    ) ?? 0;
    final agro = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM clientes WHERE segmento = 'agro'"),
    ) ?? 0;
    
    return {'total': total, 'construcao': construcao, 'agro': agro};
  }

  Future<Map<String, int>> getLeadsStats() async {
    final db = await database;
    final total = Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM leads'),
    ) ?? 0;
    final novos = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM leads WHERE status = 'novo'"),
    ) ?? 0;
    final ganhos = Sqflite.firstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM leads WHERE status = 'ganho'"),
    ) ?? 0;
    
    return {'total': total, 'novos': novos, 'ganhos': ganhos};
  }

  Future<int> getVisitasCount() async {
    final db = await database;
    return Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM visitas'),
    ) ?? 0;
  }

  Future<int> getPropostasCount() async {
    final db = await database;
    return Sqflite.firstIntValue(
      await db.rawQuery('SELECT COUNT(*) FROM propostas'),
    ) ?? 0;
  }

  Future close() async {
    final db = await database;
    db.close();
  }
}
