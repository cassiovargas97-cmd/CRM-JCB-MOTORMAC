import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/task_item.dart';
import '../providers/calendar_provider.dart';
import '../providers/tasks_provider.dart';
import '../providers/user_provider.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';

class HomeScreen extends StatefulWidget {
  final void Function(int aba) aoNavegar;

  const HomeScreen({super.key, required this.aoNavegar});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _verificarNomeUsuario(),
    );
  }

  Future<void> _verificarNomeUsuario() async {
    final userProvider = context.read<UserProvider>();
    if (!userProvider.carregado) return;
    if (userProvider.nome == null || userProvider.nome!.isEmpty) {
      if (!mounted) return;
      _mostrarDialogoBoasVindas();
    }
  }

  Future<void> _mostrarDialogoBoasVindas() async {
    final controller = TextEditingController();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Bem-vindo(a)! 👋'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Este é o seu hub de ferramentas pessoal.\nComo podemos te chamar?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(hintText: 'Seu nome'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final nome = controller.text.trim();
              context.read<UserProvider>().definirNome(
                nome.isEmpty ? 'Amigo(a)' : nome,
              );
              Navigator.pop(context);
            },
            child: const Text('Começar'),
          ),
        ],
      ),
    );
  }

  String _saudacao() {
    final hora = DateTime.now().hour;
    if (hora < 12) return 'Bom dia';
    if (hora < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final tasksProvider = context.watch<TasksProvider>();
    final calendarProvider = context.watch<CalendarProvider>();
    final weatherProvider = context.watch<WeatherProvider>();

    final nome = userProvider.nome ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Hub de Ferramentas')),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            tasksProvider.carregar(),
            calendarProvider.carregar(),
            weatherProvider.carregar(),
          ]);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${_saudacao()}${nome.isNotEmpty ? ', $nome' : ''}!',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat("EEEE, d 'de' MMMM", 'pt_BR').format(DateTime.now()),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 20),
            _CartaoClima(onTap: () => widget.aoNavegar(1)),
            const SizedBox(height: 16),
            _CartaoTarefasHoje(
              tarefas: tasksProvider.vencendoHoje,
              totalPendentes: tasksProvider.pendentes.length,
              onTap: () => widget.aoNavegar(3),
            ),
            const SizedBox(height: 16),
            _CartaoProximosEventos(
              eventos: calendarProvider.proximosEventos.take(3).toList(),
              onTap: () => widget.aoNavegar(2),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartaoClima extends StatelessWidget {
  final VoidCallback onTap;
  const _CartaoClima({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();

    Widget conteudo;
    if (weather.status == WeatherStatus.carregando) {
      conteudo = const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (weather.status == WeatherStatus.sucesso &&
        weather.dados != null) {
      final dados = weather.dados!;
      conteudo = Row(
        children: [
          Icon(dados.condicao.icone, size: 40, color: AppTheme.corPrimaria),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dados.local,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Text(
                  dados.condicao.descricao,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            '${dados.temperaturaAtual.round()}°',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      );
    } else {
      conteudo = Row(
        children: [
          Icon(Icons.cloud_off, size: 32, color: Colors.grey[500]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              weather.mensagemErro ?? 'Toque para ver a previsão do tempo',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ],
      );
    }

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(16), child: conteudo),
      ),
    );
  }
}

class _CartaoTarefasHoje extends StatelessWidget {
  final List<TaskItem> tarefas;
  final int totalPendentes;
  final VoidCallback onTap;

  const _CartaoTarefasHoje({
    required this.tarefas,
    required this.totalPendentes,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.checklist_rounded,
                    color: AppTheme.corSecundaria,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tarefas de hoje',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const Spacer(),
                  Text(
                    '$totalPendentes pendente(s)',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (tarefas.isEmpty)
                Text(
                  'Nenhuma tarefa com prazo para hoje.',
                  style: TextStyle(color: Colors.grey[600]),
                )
              else
                ...tarefas
                    .take(3)
                    .map(
                      (t) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.circle,
                              size: 6,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                t.titulo,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartaoProximosEventos extends StatelessWidget {
  final List<dynamic> eventos;
  final VoidCallback onTap;

  const _CartaoProximosEventos({required this.eventos, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.event_rounded, color: AppTheme.corAlerta),
                  const SizedBox(width: 8),
                  Text(
                    'Próximos eventos',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (eventos.isEmpty)
                Text(
                  'Nenhum evento agendado.',
                  style: TextStyle(color: Colors.grey[600]),
                )
              else
                ...eventos.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Text(
                          DateFormat('dd/MM').format(e.data),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            e.titulo,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
