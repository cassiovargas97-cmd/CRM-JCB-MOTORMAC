import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/calendar_event.dart';
import '../providers/calendar_provider.dart';
import '../theme/app_theme.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _diaFocado = DateTime.now();
  DateTime? _diaSelecionado;
  CalendarFormat _formato = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _diaSelecionado = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final calendarProvider = context.watch<CalendarProvider>();
    final eventosDoDia = calendarProvider.eventosDoDia(
      _diaSelecionado ?? _diaFocado,
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Calendário')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: TableCalendar<CalendarEvent>(
              locale: 'pt_BR',
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2035, 12, 31),
              focusedDay: _diaFocado,
              currentDay: DateTime.now(),
              selectedDayPredicate: (dia) => isSameDay(_diaSelecionado, dia),
              calendarFormat: _formato,
              eventLoader: calendarProvider.eventosDoDia,
              onFormatChanged: (formato) => setState(() => _formato = formato),
              onDaySelected: (selecionado, focado) {
                setState(() {
                  _diaSelecionado = selecionado;
                  _diaFocado = focado;
                });
              },
              onPageChanged: (focado) => _diaFocado = focado,
              calendarStyle: const CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: AppTheme.corPrimaria,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: AppTheme.corSecundaria,
                  shape: BoxShape.circle,
                ),
                markerDecoration: BoxDecoration(
                  color: AppTheme.corAlerta,
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  DateFormat(
                    "EEEE, d 'de' MMMM",
                    'pt_BR',
                  ).format(_diaSelecionado ?? _diaFocado),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: eventosDoDia.isEmpty
                ? Center(
                    child: Text(
                      'Nenhum evento neste dia.',
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: eventosDoDia.length,
                    itemBuilder: (context, index) {
                      final evento = eventosDoDia[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: const Icon(
                            Icons.event,
                            color: AppTheme.corAlerta,
                          ),
                          title: Text(evento.titulo),
                          subtitle: Text(
                            [
                              if (evento.horario != null &&
                                  evento.horario!.isNotEmpty)
                                evento.horario!,
                              if (evento.descricao.isNotEmpty) evento.descricao,
                            ].join(' · '),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (acao) {
                              if (acao == 'editar') {
                                _abrirFormulario(evento: evento);
                              } else if (acao == 'excluir') {
                                context.read<CalendarProvider>().remover(
                                  evento.id,
                                );
                              }
                            },
                            itemBuilder: (context) => const [
                              PopupMenuItem(
                                value: 'editar',
                                child: Text('Editar'),
                              ),
                              PopupMenuItem(
                                value: 'excluir',
                                child: Text('Excluir'),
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
        onPressed: () => _abrirFormulario(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _abrirFormulario({CalendarEvent? evento}) async {
    final tituloController = TextEditingController(text: evento?.titulo);
    final descricaoController = TextEditingController(text: evento?.descricao);
    final horarioController = TextEditingController(text: evento?.horario);
    DateTime dataEscolhida = evento?.data ?? _diaSelecionado ?? DateTime.now();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      evento == null ? 'Novo evento' : 'Editar evento',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: tituloController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(labelText: 'Título'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descricaoController,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Descrição (opcional)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: horarioController,
                      decoration: const InputDecoration(
                        labelText: 'Horário (ex: 14:30) — opcional',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.calendar_today),
                      title: Text(
                        DateFormat(
                          "d 'de' MMMM 'de' y",
                          'pt_BR',
                        ).format(dataEscolhida),
                      ),
                      onTap: () async {
                        final escolhida = await showDatePicker(
                          context: context,
                          initialDate: dataEscolhida,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (escolhida != null) {
                          setModalState(() => dataEscolhida = escolhida);
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () {
                          final titulo = tituloController.text.trim();
                          if (titulo.isEmpty) return;
                          final provider = context.read<CalendarProvider>();
                          if (evento == null) {
                            provider.adicionar(
                              titulo: titulo,
                              descricao: descricaoController.text.trim(),
                              data: dataEscolhida,
                              horario: horarioController.text.trim().isEmpty
                                  ? null
                                  : horarioController.text.trim(),
                            );
                          } else {
                            provider.atualizar(
                              evento.copyWith(
                                titulo: titulo,
                                descricao: descricaoController.text.trim(),
                                data: dataEscolhida,
                                horario: horarioController.text.trim(),
                              ),
                            );
                          }
                          Navigator.pop(context);
                        },
                        child: Text(evento == null ? 'Adicionar' : 'Salvar'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}
