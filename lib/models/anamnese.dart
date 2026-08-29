import 'dart:convert';

/// Tipos de campo suportados pelo formulário dinâmico de anamnese.
class TipoPerguntaAnamnese {
  static const texto = 'texto';
  static const textoLongo = 'texto_longo';
  static const simNao = 'sim_nao';
  static const multiplaEscolha = 'multipla_escolha';
  static const numero = 'numero';
  static const data = 'data';

  static const todos = [texto, textoLongo, simNao, multiplaEscolha, numero, data];

  static String label(String tipo) {
    switch (tipo) {
      case texto:
        return 'Texto curto';
      case textoLongo:
        return 'Texto longo';
      case simNao:
        return 'Sim / Não';
      case multiplaEscolha:
        return 'Múltipla escolha';
      case numero:
        return 'Número';
      case data:
        return 'Data';
      default:
        return tipo;
    }
  }
}

/// Uma pergunta do formulário de anamnese, configurável dinamicamente
/// (ordem, tipo, obrigatoriedade e ativação podem ser ajustados a qualquer momento).
class PerguntaAnamnese {
  final int? id;
  final String titulo;
  final String tipo;
  final List<String> opcoes;
  final bool obrigatoria;
  final bool ativa;
  final int ordem;
  final DateTime createdAt;

  PerguntaAnamnese({
    this.id,
    required this.titulo,
    required this.tipo,
    this.opcoes = const [],
    this.obrigatoria = false,
    this.ativa = true,
    this.ordem = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'tipo': tipo,
      'opcoes': jsonEncode(opcoes),
      'obrigatoria': obrigatoria ? 1 : 0,
      'ativa': ativa ? 1 : 0,
      'ordem': ordem,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory PerguntaAnamnese.fromMap(Map<String, dynamic> map) {
    return PerguntaAnamnese(
      id: map['id'],
      titulo: map['titulo'],
      tipo: map['tipo'],
      opcoes: map['opcoes'] != null
          ? List<String>.from(jsonDecode(map['opcoes']))
          : const [],
      obrigatoria: map['obrigatoria'] == 1,
      ativa: map['ativa'] == 1,
      ordem: map['ordem'],
      createdAt: DateTime.parse(map['created_at']),
    );
  }

  PerguntaAnamnese copyWith({
    String? titulo,
    String? tipo,
    List<String>? opcoes,
    bool? obrigatoria,
    bool? ativa,
    int? ordem,
  }) {
    return PerguntaAnamnese(
      id: id,
      titulo: titulo ?? this.titulo,
      tipo: tipo ?? this.tipo,
      opcoes: opcoes ?? this.opcoes,
      obrigatoria: obrigatoria ?? this.obrigatoria,
      ativa: ativa ?? this.ativa,
      ordem: ordem ?? this.ordem,
      createdAt: createdAt,
    );
  }
}

/// Uma resposta individual dentro de uma anamnese preenchida.
/// Guarda uma cópia do título/tipo da pergunta no momento do preenchimento,
/// para que o histórico não se perca caso o formulário seja alterado depois.
class RespostaAnamnese {
  final int? perguntaId;
  final String titulo;
  final String tipo;
  final String resposta;

  RespostaAnamnese({
    this.perguntaId,
    required this.titulo,
    required this.tipo,
    required this.resposta,
  });

  Map<String, dynamic> toMap() {
    return {
      'pergunta_id': perguntaId,
      'titulo': titulo,
      'tipo': tipo,
      'resposta': resposta,
    };
  }

  factory RespostaAnamnese.fromMap(Map<String, dynamic> map) {
    return RespostaAnamnese(
      perguntaId: map['pergunta_id'],
      titulo: map['titulo'],
      tipo: map['tipo'],
      resposta: map['resposta'] ?? '',
    );
  }
}

/// Um formulário de anamnese preenchido por um cliente antes do procedimento.
class Anamnese {
  final int? id;
  final int? clienteId;
  final String nomeCliente;
  final String? telefoneCliente;
  final List<RespostaAnamnese> respostas;
  final DateTime dataPreenchimento;

  Anamnese({
    this.id,
    this.clienteId,
    required this.nomeCliente,
    this.telefoneCliente,
    required this.respostas,
    DateTime? dataPreenchimento,
  }) : dataPreenchimento = dataPreenchimento ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'nome_cliente': nomeCliente,
      'telefone_cliente': telefoneCliente,
      'respostas': jsonEncode(respostas.map((r) => r.toMap()).toList()),
      'data_preenchimento': dataPreenchimento.toIso8601String(),
    };
  }

  factory Anamnese.fromMap(Map<String, dynamic> map) {
    final List<dynamic> respostasJson = jsonDecode(map['respostas']);
    return Anamnese(
      id: map['id'],
      clienteId: map['cliente_id'],
      nomeCliente: map['nome_cliente'],
      telefoneCliente: map['telefone_cliente'],
      respostas: respostasJson
          .map((r) => RespostaAnamnese.fromMap(Map<String, dynamic>.from(r)))
          .toList(),
      dataPreenchimento: DateTime.parse(map['data_preenchimento']),
    );
  }
}
