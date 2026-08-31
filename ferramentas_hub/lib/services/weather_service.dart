import 'dart:convert';

import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/weather_data.dart';

class LocationDeniedException implements Exception {
  final String message;
  LocationDeniedException(this.message);
  @override
  String toString() => message;
}

class WeatherService {
  static const _forecastUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _reverseGeoUrl =
      'https://api.bigdatacloud.net/data/reverse-geocode-client';

  Future<Position> _obterPosicaoAtual() async {
    final servicoAtivo = await Geolocator.isLocationServiceEnabled();
    if (!servicoAtivo) {
      throw LocationDeniedException(
        'O serviço de localização está desativado no aparelho.',
      );
    }

    LocationPermission permissao = await Geolocator.checkPermission();
    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();
    }

    if (permissao == LocationPermission.denied ||
        permissao == LocationPermission.deniedForever) {
      throw LocationDeniedException(
        'Permissão de localização negada. Ative nos Ajustes para ver a previsão do tempo.',
      );
    }

    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.low),
    );
  }

  Future<String> _obterNomeLocal(double lat, double lon) async {
    try {
      final uri = Uri.parse(
        '$_reverseGeoUrl?latitude=$lat&longitude=$lon&localityLanguage=pt',
      );
      final resp = await http.get(uri).timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final cidade = (data['city'] as String?)?.trim();
        final localidade = (data['locality'] as String?)?.trim();
        final estado = (data['principalSubdivision'] as String?)?.trim();
        final nome = (cidade != null && cidade.isNotEmpty)
            ? cidade
            : (localidade ?? '');
        if (nome.isNotEmpty && estado != null && estado.isNotEmpty) {
          return '$nome, $estado';
        }
        if (nome.isNotEmpty) return nome;
      }
    } catch (_) {
      // Segue sem nome de local; usaremos um rótulo genérico.
    }
    return 'Sua localização';
  }

  Future<WeatherData> obterPrevisao() async {
    final posicao = await _obterPosicaoAtual();
    final lat = posicao.latitude;
    final lon = posicao.longitude;

    final uri = Uri.parse(
      '$_forecastUrl?latitude=$lat&longitude=$lon'
      '&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m'
      '&daily=weather_code,temperature_2m_max,temperature_2m_min'
      '&timezone=auto&forecast_days=6',
    );

    final resp = await http.get(uri).timeout(const Duration(seconds: 10));
    if (resp.statusCode != 200) {
      throw Exception(
        'Não foi possível obter a previsão do tempo (${resp.statusCode}).',
      );
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final current = data['current'] as Map<String, dynamic>;
    final daily = data['daily'] as Map<String, dynamic>;

    final datas = (daily['time'] as List).cast<String>();
    final codigos = (daily['weather_code'] as List).cast<num>();
    final maximas = (daily['temperature_2m_max'] as List).cast<num>();
    final minimas = (daily['temperature_2m_min'] as List).cast<num>();

    final previsao = <DailyForecast>[
      for (var i = 0; i < datas.length; i++)
        DailyForecast(
          data: DateTime.parse(datas[i]),
          tempMax: maximas[i].toDouble(),
          tempMin: minimas[i].toDouble(),
          weatherCode: codigos[i].toInt(),
        ),
    ];

    final nomeLocal = await _obterNomeLocal(lat, lon);

    return WeatherData(
      local: nomeLocal,
      temperaturaAtual: (current['temperature_2m'] as num).toDouble(),
      sensacaoTermica: (current['apparent_temperature'] as num).toDouble(),
      umidade: (current['relative_humidity_2m'] as num).toInt(),
      velocidadeVento: (current['wind_speed_10m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      previsaoDiaria: previsao,
      atualizadoEm: DateTime.now(),
    );
  }
}
