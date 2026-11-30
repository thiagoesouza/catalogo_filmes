import 'dart:io';

import 'package:flutter/material.dart';

import '../models/filme.dart';
import 'formulario_filme_page.dart';

class DetalhesFilmePage extends StatelessWidget {
  final Filme filme;

  const DetalhesFilmePage({super.key, required this.filme});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do filme')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (filme.caminhoFoto != null &&
                File(filme.caminhoFoto!).existsSync()) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(filme.caminhoFoto!),
                  height: 220,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
            ] else if (filme.capaUrl != null && filme.capaUrl!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  filme.capaUrl!,
                  height: 220,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              filme.titulo,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            _InformacaoFilme(
              titulo: 'Diretor',
              valor: filme.diretor,
              icone: Icons.person_outline,
            ),
            _InformacaoFilme(
              titulo: 'Gênero',
              valor: filme.genero,
              icone: Icons.category_outlined,
            ),
            _InformacaoFilme(
              titulo: 'Ano',
              valor: filme.ano.toString(),
              icone: Icons.calendar_today_outlined,
            ),
            _InformacaoFilme(
              titulo: 'Status',
              valor: filme.assistido ? 'Assistido' : 'Não assistido',
              icone: filme.assistido
                  ? Icons.check_circle_outline
                  : Icons.schedule,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () async {
                final filmeEditado = await Navigator.push<Filme>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => FormularioFilmePage(filme: filme),
                  ),
                );

                if (filmeEditado != null && context.mounted) {
                  Navigator.pop(context, filmeEditado);
                }
              },
              icon: const Icon(Icons.edit),
              label: const Text('Editar filme'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final confirmar = await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text('Excluir filme'),
                      content: Text(
                        'Deseja realmente excluir "${filme.titulo}"?',
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                          },
                          child: const Text('Cancelar'),
                        ),
                        FilledButton(
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          child: const Text('Excluir'),
                        ),
                      ],
                    );
                  },
                );

                if (confirmar == true && context.mounted) {
                  Navigator.pop(context, filme.id);
                }
              },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Excluir filme'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InformacaoFilme extends StatelessWidget {
  final String titulo;
  final String valor;
  final IconData icone;

  const _InformacaoFilme({
    required this.titulo,
    required this.valor,
    required this.icone,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icone),
        title: Text(titulo),
        subtitle: Text(valor),
      ),
    );
  }
}
