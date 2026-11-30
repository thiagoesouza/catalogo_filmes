import 'package:catalogo_filmes/models/filme.dart';
import 'package:catalogo_filmes/repositories/filme_repository.dart';
import 'package:catalogo_filmes/viewmodels/filme_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeFilmeRepository implements FilmeRepository {
  List<Filme> bancoSimulado = [];
  bool simularOrigemCache = false;
  bool simularErro = false;

  @override
  Future<ResultadoCarregamento> carregarFilmes(String uid) async {
    if (simularErro) {
      throw Exception('Falha de rede');
    }
    return ResultadoCarregamento(
      filmes: List.from(bancoSimulado),
      origemCache: simularOrigemCache,
    );
  }

  @override
  Future<void> adicionarFilme(String uid, Filme filme) async {
    bancoSimulado.add(filme);
  }

  @override
  Future<void> atualizarFilme(String uid, Filme filme) async {
    final idx = bancoSimulado.indexWhere((f) => f.id == filme.id);
    if (idx != -1) bancoSimulado[idx] = filme;
  }

  @override
  Future<void> excluirFilme(String uid, String filmeId) async {
    bancoSimulado.removeWhere((f) => f.id == filmeId);
  }

  @override
  Future<void> atualizarCacheLocal(String uid, List<Filme> filmes) async {}

  @override
  Future<List<Filme>> buscarFilmesNaApi(String termo) async {
    if (simularErro) throw Exception('Erro na API');
    return bancoSimulado;
  }
}

void main() {
  late FakeFilmeRepository fakeRepo;
  late FilmeViewModel viewModel;

  const filmeExemplo = Filme(
    id: '1',
    titulo: 'Duna',
    diretor: 'Denis Villeneuve',
    genero: 'Ficção Científica',
    ano: 2021,
    assistido: false,
  );

  setUp(() {
    fakeRepo = FakeFilmeRepository();
    viewModel = FilmeViewModel(repository: fakeRepo);
  });

  group('FilmeViewModel', () {
    test(
      'deve mudar para EstadoTela.empty quando catálogo estiver vazio',
      () async {
        await viewModel.carregarFilmes('user_123');

        expect(viewModel.estado, EstadoTela.empty);
        expect(viewModel.filmes, isEmpty);
        expect(viewModel.usandoCache, isFalse);
      },
    );

    test(
      'deve carregar filmes e sinalizar modo offline quando vier do cache',
      () async {
        fakeRepo.bancoSimulado = [filmeExemplo];
        fakeRepo.simularOrigemCache = true;

        await viewModel.carregarFilmes('user_123');

        expect(viewModel.estado, EstadoTela.success);
        expect(viewModel.filmes, hasLength(1));
        expect(viewModel.usandoCache, isTrue);
      },
    );

    test(
      'deve mudar para EstadoTela.error quando carregamento falhar sem cache',
      () async {
        fakeRepo.simularErro = true;

        await viewModel.carregarFilmes('user_123');

        expect(viewModel.estado, EstadoTela.error);
        expect(viewModel.mensagemErro, isNotNull);
      },
    );

    test(
      'deve adicionar, atualizar e excluir filme mantendo lista sincronizada',
      () async {
        await viewModel.adicionarFilme('user_123', filmeExemplo);
        expect(viewModel.estado, EstadoTela.success);
        expect(viewModel.filmes.first.assistido, isFalse);

        final editado = filmeExemplo.copyWith(assistido: true);
        await viewModel.atualizarFilme('user_123', editado);
        expect(viewModel.filmes.first.assistido, isTrue);

        await viewModel.excluirFilme('user_123', '1');
        expect(viewModel.estado, EstadoTela.empty);
        expect(viewModel.filmes, isEmpty);
      },
    );
  });
}
