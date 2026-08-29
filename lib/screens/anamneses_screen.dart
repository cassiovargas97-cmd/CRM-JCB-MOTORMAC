import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/anamnese.dart';
import '../services/database_service.dart';
import 'anamnese_detalhe_screen.dart';
import 'anamnese_perguntas_screen.dart';
import 'anamnese_preenchimento_screen.dart';

class AnamnesesScreen extends StatefulWidget {
  const AnamnesesScreen({super.key});

  @override
  State<AnamnesesScreen> createState() => _AnamnesesScreenState();
}

class _AnamnesesScreenState extends State<AnamnesesScreen> {
  List<Anamnese> _anamneses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnamneses();
  }

  Future<void> _loadAnamneses() async {
    setState(() => _isLoading = true);
    final anamneses = await DatabaseService.instance.getAllAnamneses();
    setState(() {
      _anamneses = anamneses;
      _isLoading = false;
    });
  }

  Future<void> _deleteAnamnese(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar Exclusão'),
        content: const Text('Deseja realmente excluir esta anamnese?'),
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
      await DatabaseService.instance.deleteAnamnese(id);
      _loadAnamneses();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Anamnese excluída')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anamneses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Configurar formulário',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AnamnesePerguntasScreen()),
              ).then((_) => _loadAnamneses());
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _anamneses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.assignment_outlined, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Nenhuma anamnese registrada',
                        style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadAnamneses,
                  child: ListView.builder(
                    itemCount: _anamneses.length,
                    padding: const EdgeInsets.all(8),
                    itemBuilder: (context, index) {
                      final anamnese = _anamneses[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFFFB300),
                            child: Icon(Icons.assignment, color: Colors.black),
                          ),
                          title: Text(
                            anamnese.nomeCliente,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(dateFormat.format(anamnese.dataPreenchimento)),
                          trailing: PopupMenuButton(
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: 'view', child: Text('Ver detalhes')),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Excluir', style: TextStyle(color: Colors.red)),
                              ),
                            ],
                            onSelected: (value) {
                              if (value == 'view') {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => AnamneseDetalheScreen(anamnese: anamnese),
                                  ),
                                );
                              } else if (value == 'delete') {
                                _deleteAnamnese(anamnese.id!);
                              }
                            },
                          ),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AnamneseDetalheScreen(anamnese: anamnese),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AnamnesePreenchimentoScreen()),
          ).then((_) => _loadAnamneses());
        },
        icon: const Icon(Icons.add),
        label: const Text('Nova Anamnese'),
      ),
    );
  }
}
