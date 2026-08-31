import 'package:flutter/foundation.dart';

import '../models/weather_data.dart';
import '../services/weather_service.dart';

enum WeatherStatus { carregando, sucesso, semPermissao, erro }

class WeatherProvider extends ChangeNotifier {
  final _service = WeatherService();

  WeatherStatus status = WeatherStatus.carregando;
  WeatherData? dados;
  String? mensagemErro;

  Future<void> carregar() async {
    status = WeatherStatus.carregando;
    notifyListeners();
    try {
      dados = await _service.obterPrevisao();
      status = WeatherStatus.sucesso;
    } on LocationDeniedException catch (e) {
      mensagemErro = e.message;
      status = WeatherStatus.semPermissao;
    } catch (e) {
      mensagemErro = 'Não foi possível carregar o clima agora.';
      status = WeatherStatus.erro;
    }
    notifyListeners();
  }
}
