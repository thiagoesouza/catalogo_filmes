import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/filme.dart';

class FilmeCacheService {
  static String _chave(String uid) => 'cache_filmes_$uid';

  Future<void> salvarCache(String uid, List<Filme> filmes) async {
    final prefs = await SharedPreferences.getInstance();
    final listaJson = filmes.map((f) => f.toMap()).toList();
    await prefs.setString(_chave(uid), jsonEncode(listaJson));
  }

  Future<List<Filme>> lerCache(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final conteudo = prefs.getString(_chave(uid));
    if (conteudo == null || conteudo.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(conteudo) as List<dynamic>;
    final List<Filme> filmes = [];
    for (final item in decoded) {
      if (item is Map<String, dynamic>) {
        filmes.add(Filme.fromMap(item));
      }
    }
    return filmes;
  }

  Future<void> limparCache(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chave(uid));
  }
}
