import 'package:catalogo_filmes/models/filme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Filme Model', () {
    test('deve converter para Map e reconstruir via fromMap corretamente', () {
      const filmeOriginal = Filme(
        id: '101',
        titulo: 'Interestelar',
        diretor: 'Christopher Nolan',
        genero: 'Ficção Científica',
        ano: 2014,
        assistido: true,
        capaUrl: 'https://exemplo.com/capa.jpg',
      );

      final map = filmeOriginal.toMap();
      final reconstruido = Filme.fromMap(map);

      expect(reconstruido.id, '101');
      expect(reconstruido.titulo, 'Interestelar');
      expect(reconstruido.diretor, 'Christopher Nolan');
      expect(reconstruido.genero, 'Ficção Científica');
      expect(reconstruido.ano, 2014);
      expect(reconstruido.assistido, isTrue);
      expect(reconstruido.capaUrl, 'https://exemplo.com/capa.jpg');
    });

    test('copyWith deve atualizar apenas os campos informados', () {
      const filme = Filme(
        id: '1',
        titulo: 'Matrix',
        diretor: 'Wachowski',
        genero: 'Ação',
        ano: 1999,
        assistido: false,
      );

      final atualizado = filme.copyWith(assistido: true, ano: 2000);

      expect(atualizado.id, '1');
      expect(atualizado.titulo, 'Matrix');
      expect(atualizado.assistido, isTrue);
      expect(atualizado.ano, 2000);
    });
  });
}
