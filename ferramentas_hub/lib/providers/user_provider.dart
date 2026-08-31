import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProvider extends ChangeNotifier {
  static const _chaveNome = 'nome_usuario';

  String? nome;
  bool carregado = false;

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    nome = prefs.getString(_chaveNome);
    carregado = true;
    notifyListeners();
  }

  Future<void> definirNome(String novoNome) async {
    final prefs = await SharedPreferences.getInstance();
    final valor = novoNome.trim();
    await prefs.setString(_chaveNome, valor);
    nome = valor;
    notifyListeners();
  }
}
