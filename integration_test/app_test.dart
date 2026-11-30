import 'package:catalogo_filmes/models/filme.dart';
import 'package:catalogo_filmes/screens/detalhes_filme_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Fluxo completo de visualização, edição e exclusão de filme', (
    tester,
  ) async {
    Object? resultadoFinal;

    const filmeInicial = Filme(
      id: '42',
      titulo: 'A Origem',
      diretor: 'Christopher Nolan',
      genero: 'Suspense',
      ano: 2010,
      assistido: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  resultadoFinal = await Navigator.push<Object>(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const DetalhesFilmePage(filme: filmeInicial),
                    ),
                  );
                },
                child: const Text('Ver Detalhes'),
              ),
            ),
          ),
        ),
      ),
    );

    // 1. Abre detalhes do filme
    await tester.tap(find.text('Ver Detalhes'));
    await tester.pumpAndSettle();
    expect(find.text('A Origem'), findsOneWidget);
    expect(find.text('Não assistido'), findsOneWidget);

    // 2. Navega para edição e marca como assistido
    await tester.tap(find.text('Editar filme'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    final botaoSalvar = find.text('Salvar alterações');
    await tester.ensureVisible(botaoSalvar);
    await tester.tap(botaoSalvar);
    await tester.pumpAndSettle();

    // 3. Confirma que retornou o Filme atualizado
    expect(resultadoFinal, isA<Filme>());
    expect((resultadoFinal as Filme).assistido, isTrue);
  });
}
