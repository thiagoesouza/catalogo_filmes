import 'package:flutter/material.dart';

class EstadoVazio extends StatelessWidget {
  final VoidCallback onAdicionar;

  const EstadoVazio({super.key, required this.onAdicionar});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.movie_outlined,
              size: 72,
              semanticLabel: 'Ícone de filme',
            ),
            const SizedBox(height: 16),
            Text(
              'Nenhum filme cadastrado',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Adicione seu primeiro filme ao catálogo.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onAdicionar,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar filme'),
            ),
          ],
        ),
      ),
    );
  }
}
