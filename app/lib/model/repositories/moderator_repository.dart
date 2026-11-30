import 'dart:convert';

import 'package:flutter/services.dart';

// Confere logins de moderador usando o arquivo assets/data/moderators.json.
//
// ATENÇÃO: a senha fica em texto puro dentro do app. Isso serve para um
// trabalho de faculdade, mas em um app de verdade a senha NUNCA ficaria aqui:
// a conferência seria feita em um servidor.
class ModeratorRepository {
  // Lê o arquivo e devolve a lista de moderadores (cada um é um mapa
  // com "login" e "password").
  Future<List<dynamic>> _loadModerators() async {
    final text = await rootBundle.loadString('assets/data/moderators.json');
    return jsonDecode(text) as List<dynamic>;
  }

  // true se existe um moderador com este login e esta senha.
  Future<bool> checkLogin(String login, String password) async {
    final moderators = await _loadModerators();
    for (final moderator in moderators) {
      if (moderator['login'] == login && moderator['password'] == password) {
        return true;
      }
    }
    return false;
  }

  // true se o nome é igual ao login de algum moderador (ignorando maiúsculas).
  // Serve para impedir que um usuário comum se passe pelo moderador.
  Future<bool> isReservedName(String name) async {
    final moderators = await _loadModerators();
    for (final moderator in moderators) {
      final login = moderator['login'].toString().toLowerCase();
      if (login == name.toLowerCase()) return true;
    }
    return false;
  }
}
