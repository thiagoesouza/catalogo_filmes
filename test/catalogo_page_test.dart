import 'package:catalogo_filmes/models/filme.dart';
import 'package:catalogo_filmes/repositories/filme_repository.dart';
import 'package:catalogo_filmes/screens/catalago_page.dart';
import 'package:catalogo_filmes/services/auth_service.dart';
import 'package:catalogo_filmes/viewmodels/auth_viewmodel.dart';
import 'package:catalogo_filmes/viewmodels/filme_viewmodel.dart';
import 'package:catalogo_filmes/widgets/estado_vazio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeUser implements User {
  @override
  String get uid => 'user_123';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeAuthService implements AuthService {
  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  User? get currentUser => FakeUser();

  @override
  Future<User?> entrar({required String email, required String senha}) async =>
      FakeUser();

  @override
  Future<User?> cadastrar({
    required String email,
    required String senha,
  }) async => FakeUser();

  @override
  Future<void> sair() async {}
}

class FakeFilmeRepository implements FilmeRepository {
  List<Filme> filmes = [];

  @override
  Future<ResultadoCarregamento> carregarFilmes(String uid) async {
    return ResultadoCarregamento(filmes: filmes, origemCache: false);
  }

  @override
  Future<void> adicionarFilme(String uid, Filme filme) async {
    filmes.add(filme);
  }

  @override
  Future<void> atualizarFilme(String uid, Filme filme) async {}

  @override
  Future<void> excluirFilme(String uid, String filmeId) async {}

  @override
  Future<void> atualizarCacheLocal(String uid, List<Filme> filmes) async {}

  @override
  Future<List<Filme>> buscarFilmesNaApi(String termo) async => [];
}

void main() {
  testWidgets('exibe o estado vazio quando não existem filmes', (tester) async {
    final authVm = AuthViewModel(authService: FakeAuthService());
    final filmeVm = FilmeViewModel(repository: FakeFilmeRepository());

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthViewModel>.value(value: authVm),
          ChangeNotifierProvider<FilmeViewModel>.value(value: filmeVm),
        ],
        child: const MaterialApp(home: CatalogoPage()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.byType(EstadoVazio), findsOneWidget);
  });
}
