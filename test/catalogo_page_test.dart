import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:catalogo_filmes/screens/catalago_page.dart';
import 'package:catalogo_filmes/screens/formulario_filme_page.dart';

void main() {
  testWidgets('exibe o estado vazio quando não existem filmes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: CatalogoPage()));

    expect(find.text('Meu Catálogo'), findsOneWidget);
    expect(find.text('Adicionar'), findsWidgets);
    expect(find.byIcon(Icons.add), findsWidgets);
  });

  testWidgets('formulário rejeita campos obrigatórios vazios', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FormularioFilmePage()));

    await tester.tap(find.text('Adicionar filme'));
    await tester.pump();

    expect(find.text('Campo obrigatório'), findsNWidgets(3));

    expect(find.text('Informe o ano'), findsOneWidget);
  });
}
