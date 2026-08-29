import 'package:flutter/material.dart';
import '../models/anamnese.dart';
import '../services/database_service.dart';
import 'anamnese_pergunta_form_screen.dart';

class AnamnesePerguntasScreen extends StatefulWidget {
  const AnamnesePerguntasScreen({super.key});

  @override
  State<AnamnesePerguntasScreen> createState() => _AnamnesePerguntasScreenState();
}

class _AnamnesePerguntasScreenState extends State<AnamnesePerguntasScreen> {
  List<PerguntaAnamnese> _perguntas = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPerguntas();
  }

  Future<void> _loadPerguntas() async {
    setState(() => _isLoading = true);
    final perguntas = await DatabaseService.instance.getAllPerguntasAnamnese();
    setState(() {
      _perguntas = perguntas;
      _isLoading = false;
    });
  }

  Future<void> _toggleAtiva(PerguntaAnamnese pergunta, bool ativa) async {
    await DatabaseService.instance.updatePerguntaAnamnese(
      pergunta.copyWith(ativa: ativa),
    );
    _loadPerguntas();
  }

  Future<void> _reorder(int oldIndex, int newIndex) async {
    setState(() {
      if (newIndex > oldIndex) newIndex -= 1;
      final item = _perguntas.removeAt(oldIndex);
      _perguntas.insert(newIndex, item);
    });
    await DatabaseService.instance.reordenarPerguntasAnamnese(_perguntas);
  }

  Future<void> _deletePergunta(PerguntaAnamnese pergunta) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Pergunta'),
        content: Text('Deseja realmente excluir "${pergunta.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await DatabaseService.instance.deletePerguntaAnamnese(pergunta.id!);
      _loadPerguntas();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Formulário de Anamnese'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: Colors.blue[50],
                  child: const Text(
                    'Arraste para reordenar. Ative ou desative perguntas para '
                    'personalizar o que os clientes preenchem antes do procedimento.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
                Expanded(
                  child: _perguntas.isEmpty
                      ? Center(
                          child: Text(
                            'Nenhuma pergunta cadastrada',
                            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                          ),
                        )
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.all(8),
                          itemCount: _perguntas.length,
                          onReorder: _reorder,
                          itemBuilder: (context, index) {
                            final pergunta = _perguntas[index];
                            return Card(
                              key: ValueKey(pergunta.id),
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: const Icon(Icons.drag_handle),
                                title: Text(
                                  pergunta.titulo,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: pergunta.ativa ? null : Colors.grey,
                                  ),
                                ),
                                subtitle: Text(
                                  '${TipoPerguntaAnamnese.label(pergunta.tipo)}'
                                  '${pergunta.obrigatoria ? ' • Obrigatória' : ''}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Switch(
                                      value: pergunta.ativa,
                                      onChanged: (value) => _toggleAtiva(pergunta, value),
                                    ),
                                    PopupMenuButton(
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(value: 'edit', child: Text('Editar')),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Excluir', style: TextStyle(color: Colors.red)),
                                        ),
                                      ],
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => AnamnesePerguntaFormScreen(pergunta: pergunta),
                                            ),
                                          ).then((_) => _loadPerguntas());
                                        } else if (value == 'delete') {
                                          _deletePergunta(pergunta);
                                        }
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AnamnesePerguntaFormScreen(proximaOrdem: _perguntas.length),
            ),
          ).then((_) => _loadPerguntas());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
