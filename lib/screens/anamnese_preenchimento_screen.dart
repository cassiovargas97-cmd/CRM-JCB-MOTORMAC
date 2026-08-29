import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/anamnese.dart';
import '../models/cliente.dart';
import '../services/database_service.dart';

class AnamnesePreenchimentoScreen extends StatefulWidget {
  final Cliente? cliente;

  const AnamnesePreenchimentoScreen({super.key, this.cliente});

  @override
  State<AnamnesePreenchimentoScreen> createState() => _AnamnesePreenchimentoScreenState();
}

class _AnamnesePreenchimentoScreenState extends State<AnamnesePreenchimentoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _dateFormat = DateFormat('dd/MM/yyyy');

  late TextEditingController _nomeController;
  late TextEditingController _telefoneController;

  List<PerguntaAnamnese> _perguntas = [];
  final Map<int, dynamic> _respostas = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _nomeController = TextEditingController(text: widget.cliente?.nome);
    _telefoneController = TextEditingController(text: widget.cliente?.telefone);
    _loadPerguntas();
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    super.dispose();
  }

  Future<void> _loadPerguntas() async {
    final perguntas = await DatabaseService.instance.getPerguntasAnamneseAtivas();
    setState(() {
      _perguntas = perguntas;
      for (final pergunta in perguntas) {
        if (pergunta.tipo == TipoPerguntaAnamnese.simNao) {
          _respostas[pergunta.id!] = false;
        }
      }
      _isLoading = false;
    });
  }

  Future<void> _pickDate(PerguntaAnamnese pergunta) async {
    final data = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (data != null) {
      setState(() => _respostas[pergunta.id!] = data);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    for (final pergunta in _perguntas) {
      if (pergunta.obrigatoria) {
        final resposta = _respostas[pergunta.id!];
        final vazia = resposta == null ||
            (resposta is String && resposta.trim().isEmpty);
        if (vazia) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Responda: "${pergunta.titulo}"')),
          );
          return;
        }
      }
    }

    setState(() => _isSaving = true);

    final respostas = _perguntas.map((pergunta) {
      final valor = _respostas[pergunta.id!];
      String texto;
      if (valor == null) {
        texto = '';
      } else if (pergunta.tipo == TipoPerguntaAnamnese.simNao) {
        texto = (valor as bool) ? 'Sim' : 'Não';
      } else if (pergunta.tipo == TipoPerguntaAnamnese.data) {
        texto = _dateFormat.format(valor as DateTime);
      } else {
        texto = valor.toString();
      }
      return RespostaAnamnese(
        perguntaId: pergunta.id,
        titulo: pergunta.titulo,
        tipo: pergunta.tipo,
        resposta: texto,
      );
    }).toList();

    final anamnese = Anamnese(
      clienteId: widget.cliente?.id,
      nomeCliente: _nomeController.text.trim(),
      telefoneCliente: _telefoneController.text.trim().isEmpty
          ? null
          : _telefoneController.text.trim(),
      respostas: respostas,
    );

    try {
      await DatabaseService.instance.createAnamnese(anamnese);
      if (!mounted) return;
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Anamnese registrada com sucesso!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Widget _buildCampo(PerguntaAnamnese pergunta) {
    final label = pergunta.obrigatoria ? '${pergunta.titulo} *' : pergunta.titulo;

    switch (pergunta.tipo) {
      case TipoPerguntaAnamnese.simNao:
        return Card(
          child: SwitchListTile(
            title: Text(pergunta.titulo),
            value: _respostas[pergunta.id!] as bool? ?? false,
            onChanged: (value) => setState(() => _respostas[pergunta.id!] = value),
          ),
        );

      case TipoPerguntaAnamnese.multiplaEscolha:
        return Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
                ),
                ...pergunta.opcoes.map((opcao) => RadioListTile<String>(
                      title: Text(opcao),
                      value: opcao,
                      groupValue: _respostas[pergunta.id!] as String?,
                      onChanged: (value) => setState(() => _respostas[pergunta.id!] = value),
                    )),
              ],
            ),
          ),
        );

      case TipoPerguntaAnamnese.data:
        final dataSelecionada = _respostas[pergunta.id!] as DateTime?;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: InkWell(
            onTap: () => _pickDate(pergunta),
            child: InputDecorator(
              decoration: InputDecoration(
                labelText: label,
                prefixIcon: const Icon(Icons.calendar_today),
              ),
              child: Text(
                dataSelecionada != null ? _dateFormat.format(dataSelecionada) : 'Selecionar data',
              ),
            ),
          ),
        );

      case TipoPerguntaAnamnese.numero:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: TextFormField(
            decoration: InputDecoration(labelText: label),
            keyboardType: TextInputType.number,
            validator: pergunta.obrigatoria
                ? (value) => (value == null || value.trim().isEmpty) ? 'Campo obrigatório' : null
                : null,
            onChanged: (value) => _respostas[pergunta.id!] = value,
          ),
        );

      case TipoPerguntaAnamnese.textoLongo:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: TextFormField(
            decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
            maxLines: 4,
            validator: pergunta.obrigatoria
                ? (value) => (value == null || value.trim().isEmpty) ? 'Campo obrigatório' : null
                : null,
            onChanged: (value) => _respostas[pergunta.id!] = value,
          ),
        );

      case TipoPerguntaAnamnese.texto:
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: TextFormField(
            decoration: InputDecoration(labelText: label),
            validator: pergunta.obrigatoria
                ? (value) => (value == null || value.trim().isEmpty) ? 'Campo obrigatório' : null
                : null,
            onChanged: (value) => _respostas[pergunta.id!] = value,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ficha de Anamnese'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Preencha as informações abaixo antes de iniciar o procedimento.',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nomeController,
                      decoration: const InputDecoration(
                        labelText: 'Nome completo *',
                        prefixIcon: Icon(Icons.person),
                      ),
                      enabled: widget.cliente == null,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Campo obrigatório';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _telefoneController,
                      decoration: const InputDecoration(
                        labelText: 'Telefone',
                        prefixIcon: Icon(Icons.phone),
                      ),
                      enabled: widget.cliente == null,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: 16),
                    if (_perguntas.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text('Nenhuma pergunta configurada para este formulário.'),
                      )
                    else
                      ..._perguntas.map(_buildCampo),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('ENVIAR'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
