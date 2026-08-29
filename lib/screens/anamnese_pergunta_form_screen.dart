import 'package:flutter/material.dart';
import '../models/anamnese.dart';
import '../services/database_service.dart';

class AnamnesePerguntaFormScreen extends StatefulWidget {
  final PerguntaAnamnese? pergunta;
  final int proximaOrdem;

  const AnamnesePerguntaFormScreen({
    super.key,
    this.pergunta,
    this.proximaOrdem = 0,
  });

  @override
  State<AnamnesePerguntaFormScreen> createState() => _AnamnesePerguntaFormScreenState();
}

class _AnamnesePerguntaFormScreenState extends State<AnamnesePerguntaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tituloController;
  late TextEditingController _opcaoController;
  late String _tipo;
  late bool _obrigatoria;
  late bool _ativa;
  late List<String> _opcoes;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tituloController = TextEditingController(text: widget.pergunta?.titulo);
    _opcaoController = TextEditingController();
    _tipo = widget.pergunta?.tipo ?? TipoPerguntaAnamnese.texto;
    _obrigatoria = widget.pergunta?.obrigatoria ?? false;
    _ativa = widget.pergunta?.ativa ?? true;
    _opcoes = List<String>.from(widget.pergunta?.opcoes ?? const []);
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _opcaoController.dispose();
    super.dispose();
  }

  void _addOpcao() {
    final texto = _opcaoController.text.trim();
    if (texto.isEmpty) return;
    setState(() {
      _opcoes.add(texto);
      _opcaoController.clear();
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tipo == TipoPerguntaAnamnese.multiplaEscolha && _opcoes.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Adicione ao menos 2 opções')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final pergunta = PerguntaAnamnese(
      id: widget.pergunta?.id,
      titulo: _tituloController.text.trim(),
      tipo: _tipo,
      opcoes: _tipo == TipoPerguntaAnamnese.multiplaEscolha ? _opcoes : const [],
      obrigatoria: _obrigatoria,
      ativa: _ativa,
      ordem: widget.pergunta?.ordem ?? widget.proximaOrdem,
    );

    try {
      if (widget.pergunta == null) {
        await DatabaseService.instance.createPerguntaAnamnese(pergunta);
      } else {
        await DatabaseService.instance.updatePerguntaAnamnese(pergunta);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pergunta == null ? 'Nova Pergunta' : 'Editar Pergunta'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Pergunta *',
                  prefixIcon: Icon(Icons.help_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Campo obrigatório';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _tipo,
                decoration: const InputDecoration(
                  labelText: 'Tipo de resposta *',
                  prefixIcon: Icon(Icons.list_alt),
                ),
                items: TipoPerguntaAnamnese.todos
                    .map((tipo) => DropdownMenuItem(
                          value: tipo,
                          child: Text(TipoPerguntaAnamnese.label(tipo)),
                        ))
                    .toList(),
                onChanged: (value) => setState(() => _tipo = value!),
              ),
              if (_tipo == TipoPerguntaAnamnese.multiplaEscolha) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _opcaoController,
                        decoration: const InputDecoration(labelText: 'Nova opção'),
                        onFieldSubmitted: (_) => _addOpcao(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: _addOpcao,
                    ),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: _opcoes
                      .map((opcao) => Chip(
                            label: Text(opcao),
                            onDeleted: () => setState(() => _opcoes.remove(opcao)),
                          ))
                      .toList(),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Obrigatória'),
                subtitle: const Text('Cliente precisa responder para enviar o formulário'),
                value: _obrigatoria,
                onChanged: (value) => setState(() => _obrigatoria = value),
              ),
              SwitchListTile(
                title: const Text('Ativa'),
                subtitle: const Text('Exibir esta pergunta no formulário'),
                value: _ativa,
                onChanged: (value) => setState(() => _ativa = value),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('SALVAR'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
