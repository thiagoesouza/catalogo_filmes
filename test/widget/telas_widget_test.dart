import 'package:catalogo_filmes/models/filme.dart';
import 'package:catalogo_filmes/screens/formulario_filme_page.dart';
import 'package:catalogo_filmes/screens/login_page.dart';
import 'package:catalogo_filmes/services/auth_service.dart';
import 'package:catalogo_filmes/viewmodels/auth_viewmodel.dart';
import 'package:catalogo_filmes/widgets/banner_offline.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class FakeAuthService implements AuthService {
  @override
  Stream<User?> get authStateChanges => const Stream.empty();

  @override
  User? get currentUser => null;

  @override
  Future<User?> entrar({required String email, required String senha}) async {
    return null;
  }

  @override
  Future<User?> cadastrar({
    required String email,
    required String senha,
  }) async {
    return null;
  }

  @override
  Future<void> sair() async {}
}

void main() {
  group('Testes de Widget', () {
    testWidgets(
      'FormularioFilmePage deve validar campos vazios ao tentar salvar',
      (tester) async {
        await tester.pumpWidget(const MaterialApp(home: FormularioFilmePage()));

        final botaoSalvar = find.text('Adicionar filme');
        await tester.ensureVisible(botaoSalvar);
        await tester.tap(botaoSalvar);
        await tester.pumpAndSettle();

        expect(find.text('Campo obrigatório'), findsNWidgets(3));
        expect(find.text('Informe o ano'), findsOneWidget);
      },
    );

    testWidgets(
      'FormularioFilmePage deve retornar Filme preenchido quando dados forem válidos',
      (tester) async {
        Filme? filmeRetornado;

        await tester.pumpWidget(
          MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    filmeRetornado = await Navigator.push<Filme>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FormularioFilmePage(),
                      ),
                    );
                  },
                  child: const Text('Abrir'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Abrir'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextFormField, 'Título'),
          'Oppenheimer',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Diretor'),
          'Christopher Nolan',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Gênero'),
          'Drama',
        );
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Ano'),
          '2023',
        );

        final botaoSalvar = find.text('Adicionar filme');
        await tester.ensureVisible(botaoSalvar);
        await tester.tap(botaoSalvar);
        await tester.pumpAndSettle();

        expect(filmeRetornado, isNotNull);
        expect(filmeRetornado!.titulo, 'Oppenheimer');
        expect(filmeRetornado!.ano, 2023);
      },
    );

    testWidgets(
      'BannerOffline deve exibir aviso e disparar callback ao clicar em Atualizar',
      (tester) async {
        var clicou = false;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: BannerOffline(onTentarNovamente: () => clicou = true),
            ),
          ),
        );

        expect(
          find.text('Modo offline — exibindo catálogo salvo em cache local.'),
          findsOneWidget,
        );

        await tester.tap(find.text('Atualizar'));
        expect(clicou, isTrue);
      },
    );

    testWidgets('LoginPage deve alternar entre modo Login e Cadastro', (
      tester,
    ) async {
      final authVm = AuthViewModel(authService: FakeAuthService());

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthViewModel>.value(
          value: authVm,
          child: const MaterialApp(home: LoginPage()),
        ),
      );

      expect(find.text('Entrar'), findsOneWidget);

      await tester.tap(find.text('Não tem conta? Criar agora'));
      await tester.pumpAndSettle();

      expect(find.text('Cadastrar'), findsOneWidget);
    });
  });
}
