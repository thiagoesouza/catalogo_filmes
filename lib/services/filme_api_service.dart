import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/filme.dart';

class FilmeApiService {
  final http.Client _client;

  FilmeApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Filme>> buscarFilmesOnline(String termo) async {
    final consulta = termo.trim().isEmpty ? 'batman' : termo.trim();
    final termoCodificado = Uri.encodeComponent(consulta.toLowerCase());
    final uri = Uri.parse(
      'https://v3.sg.media-imdb.com/suggestion/x/$termoCodificado.json',
    );

    try {
      final response = await _client
          .get(uri)
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception('Erro na API externa (HTTP ${response.statusCode}).');
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final results = data['d'] as List<dynamic>? ?? [];

      final List<Filme> filmes = [];
      for (final item in results) {
        if (item is Map) {
          final mapa = Map<String, dynamic>.from(item);
          final titulo = mapa['l']?.toString();
          if (titulo == null || titulo.isEmpty) continue;

          final imagem = mapa['i'];
          String? capaUrl;
          if (imagem is Map && imagem['imageUrl'] != null) {
            capaUrl = imagem['imageUrl'].toString();
          }

          filmes.add(
            Filme(
              id:
                  mapa['id']?.toString() ??
                  DateTime.now().millisecondsSinceEpoch.toString(),
              titulo: titulo,
              diretor: mapa['s']?.toString() ?? 'Não informado',
              genero: mapa['q']?.toString() ?? 'Filme',
              ano: (mapa['y'] is int)
                  ? mapa['y'] as int
                  : int.tryParse(mapa['y']?.toString() ?? '') ??
                        DateTime.now().year,
              assistido: false,
              capaUrl: capaUrl,
            ),
          );
        }
      }
      return filmes;
    } on SocketException {
      throw Exception('Sem conexão com a internet para consultar a API.');
    } on FormatException {
      throw Exception('Resposta inválida recebida do serviço Web.');
    }
  }
}
