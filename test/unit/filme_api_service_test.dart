import 'dart:convert';

import 'package:catalogo_filmes/services/filme_api_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('FilmeApiService', () {
    test(
      'deve retornar lista de filmes quando API responder HTTP 200',
      () async {
        final mockClient = MockClient((request) async {
          final payload = {
            'd': [
              {
                'id': 'tt0133093',
                'l': 'The Matrix',
                's': 'Keanu Reeves, Laurence Fishburne',
                'q': 'feature',
                'y': 1999,
                'i': {'imageUrl': 'https://exemplo.com/matrix.jpg'},
              },
            ],
          };
          return http.Response(jsonEncode(payload), 200);
        });

        final service = FilmeApiService(client: mockClient);
        final filmes = await service.buscarFilmesOnline('Matrix');

        expect(filmes, hasLength(1));
        expect(filmes.first.titulo, 'The Matrix');
        expect(filmes.first.ano, 1999);
        expect(filmes.first.capaUrl, 'https://exemplo.com/matrix.jpg');
      },
    );

    test('deve lançar exceção quando API retornar erro HTTP 500', () async {
      final mockClient = MockClient((_) async {
        return http.Response('Erro interno', 500);
      });

      final service = FilmeApiService(client: mockClient);

      expect(() => service.buscarFilmesOnline('Matrix'), throwsException);
    });
  });
}
