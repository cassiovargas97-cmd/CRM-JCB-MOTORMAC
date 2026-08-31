import 'package:flutter/material.dart';

/// Mapeia códigos WMO (usados pela Open-Meteo) para descrição em
/// português e um ícone representativo.
class WeatherCondition {
  final String descricao;
  final IconData icone;

  const WeatherCondition(this.descricao, this.icone);

  static WeatherCondition fromCode(int code) {
    switch (code) {
      case 0:
        return const WeatherCondition('Céu limpo', Icons.wb_sunny);
      case 1:
      case 2:
        return const WeatherCondition('Poucas nuvens', Icons.wb_cloudy);
      case 3:
        return const WeatherCondition('Nublado', Icons.cloud);
      case 45:
      case 48:
        return const WeatherCondition('Neblina', Icons.foggy);
      case 51:
      case 53:
      case 55:
        return const WeatherCondition('Garoa', Icons.grain);
      case 56:
      case 57:
        return const WeatherCondition('Garoa congelante', Icons.ac_unit);
      case 61:
      case 63:
      case 65:
        return const WeatherCondition('Chuva', Icons.umbrella);
      case 66:
      case 67:
        return const WeatherCondition('Chuva congelante', Icons.ac_unit);
      case 71:
      case 73:
      case 75:
      case 77:
        return const WeatherCondition('Neve', Icons.ac_unit);
      case 80:
      case 81:
      case 82:
        return const WeatherCondition('Pancadas de chuva', Icons.umbrella);
      case 85:
      case 86:
        return const WeatherCondition('Pancadas de neve', Icons.ac_unit);
      case 95:
        return const WeatherCondition('Trovoadas', Icons.thunderstorm);
      case 96:
      case 99:
        return const WeatherCondition(
          'Trovoadas com granizo',
          Icons.thunderstorm,
        );
      default:
        return const WeatherCondition('Sem informação', Icons.help_outline);
    }
  }
}

class DailyForecast {
  final DateTime data;
  final double tempMax;
  final double tempMin;
  final int weatherCode;

  const DailyForecast({
    required this.data,
    required this.tempMax,
    required this.tempMin,
    required this.weatherCode,
  });
}

class WeatherData {
  final String local;
  final double temperaturaAtual;
  final double sensacaoTermica;
  final int umidade;
  final double velocidadeVento;
  final int weatherCode;
  final List<DailyForecast> previsaoDiaria;
  final DateTime atualizadoEm;

  const WeatherData({
    required this.local,
    required this.temperaturaAtual,
    required this.sensacaoTermica,
    required this.umidade,
    required this.velocidadeVento,
    required this.weatherCode,
    required this.previsaoDiaria,
    required this.atualizadoEm,
  });

  WeatherCondition get condicao => WeatherCondition.fromCode(weatherCode);
}
