import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/weather_data.dart';
import '../providers/weather_provider.dart';
import '../theme/app_theme.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Previsão do Tempo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<WeatherProvider>().carregar(),
          ),
        ],
      ),
      body: _corpo(context, weather),
    );
  }

  Widget _corpo(BuildContext context, WeatherProvider weather) {
    switch (weather.status) {
      case WeatherStatus.carregando:
        return const Center(child: CircularProgressIndicator());
      case WeatherStatus.semPermissao:
        return _estadoVazio(
          icone: Icons.location_off,
          mensagem:
              weather.mensagemErro ?? 'Permissão de localização necessária.',
          onTentarNovamente: () => context.read<WeatherProvider>().carregar(),
        );
      case WeatherStatus.erro:
        return _estadoVazio(
          icone: Icons.cloud_off,
          mensagem:
              weather.mensagemErro ?? 'Não foi possível carregar o clima.',
          onTentarNovamente: () => context.read<WeatherProvider>().carregar(),
        );
      case WeatherStatus.sucesso:
        final dados = weather.dados!;
        return RefreshIndicator(
          onRefresh: () => context.read<WeatherProvider>().carregar(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _cartaoAtual(context, dados),
              const SizedBox(height: 20),
              Text(
                'Próximos dias',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              ...dados.previsaoDiaria
                  .skip(1)
                  .map((dia) => _linhaPrevisao(context, dia)),
            ],
          ),
        );
    }
  }

  Widget _estadoVazio({
    required IconData icone,
    required String mensagem,
    required VoidCallback onTentarNovamente,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 56, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(mensagem, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onTentarNovamente,
              child: const Text('Tentar novamente'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartaoAtual(BuildContext context, WeatherData dados) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(dados.local, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Icon(dados.condicao.icone, size: 64, color: AppTheme.corPrimaria),
            const SizedBox(height: 8),
            Text(
              '${dados.temperaturaAtual.round()}°',
              style: Theme.of(context).textTheme.displayMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              dados.condicao.descricao,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _indicador(
                  Icons.thermostat,
                  'Sensação',
                  '${dados.sensacaoTermica.round()}°',
                ),
                _indicador(Icons.water_drop, 'Umidade', '${dados.umidade}%'),
                _indicador(
                  Icons.air,
                  'Vento',
                  '${dados.velocidadeVento.round()} km/h',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _indicador(IconData icone, String rotulo, String valor) {
    return Column(
      children: [
        Icon(icone, color: Colors.grey[600]),
        const SizedBox(height: 4),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(rotulo, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _linhaPrevisao(BuildContext context, DailyForecast dia) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            SizedBox(
              width: 90,
              child: Text(
                DateFormat("EEE, d/MM", 'pt_BR').format(dia.data),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Icon(
              WeatherCondition.fromCode(dia.weatherCode).icone,
              color: AppTheme.corPrimaria,
            ),
            const Spacer(),
            Text(
              '${dia.tempMin.round()}°',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(width: 8),
            Text(
              '${dia.tempMax.round()}°',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
