import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/anamnese.dart';

class AnamneseDetalheScreen extends StatelessWidget {
  final Anamnese anamnese;

  const AnamneseDetalheScreen({super.key, required this.anamnese});

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anamnese'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    anamnese.nomeCliente,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  if (anamnese.telefoneCliente != null) ...[
                    const SizedBox(height: 4),
                    Text('Tel: ${anamnese.telefoneCliente}'),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Preenchido em ${dateFormat.format(anamnese.dataPreenchimento)}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ...anamnese.respostas.map(
            (resposta) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resposta.titulo,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.grey),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      resposta.resposta.isEmpty ? '—' : resposta.resposta,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
