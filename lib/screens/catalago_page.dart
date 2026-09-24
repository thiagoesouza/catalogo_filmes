import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../widgets/estado_vazio.dart';
import 'formulario_filme_page.dart';
import 'detalhes_filme_page.dart';

class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key});

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  final List<Filme> _filmes = [];

  Future<void> _adicionarFilme() async {
    final novoFilme = await Navigator.push<Filme>(
      context,
      MaterialPageRoute(builder: (context) => const FormularioFilmePage()),
    );

    if (novoFilme == null) {
      return;
    }

    setState(() {
      _filmes.add(novoFilme);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meu Catálogo')),

      body: _filmes.isEmpty
          ? EstadoVazio(onAdicionar: _adicionarFilme)
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _filmes.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final filme = _filmes[index];

                return Semantics(
                  button: true,
                  label: 'Abrir detalhes do filme ${filme.titulo}',
                  child: Card(
                    child: ListTile(
                      onTap: () async {
                        final resultado = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                DetalhesFilmePage(filme: filme),
                          ),
                        );

                        if (resultado == null) {
                          return;
                        }

                        if (resultado is Filme) {
                          final indice = _filmes.indexWhere(
                            (item) => item.id == resultado.id,
                          );

                          if (indice != -1) {
                            setState(() {
                              _filmes[indice] = resultado;
                            });
                          }
                        }

                        if (resultado is String) {
                          setState(() {
                            _filmes.removeWhere((item) => item.id == resultado);
                          });
                        }
                      },
                      leading: Icon(
                        filme.assistido
                            ? Icons.check_circle
                            : Icons.movie_outlined,
                      ),
                      title: Text(filme.titulo),
                      subtitle: Text(
                        '${filme.diretor} • ${filme.genero} • ${filme.ano}',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionarFilme,
        tooltip: 'Adicionar filme',
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
    );
  }
}
