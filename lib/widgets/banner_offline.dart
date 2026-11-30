import 'package:flutter/material.dart';

class BannerOffline extends StatelessWidget {
  final VoidCallback onTentarNovamente;

  const BannerOffline({super.key, required this.onTentarNovamente});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(Icons.cloud_off, color: colorScheme.onTertiaryContainer),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Modo offline — exibindo catálogo salvo em cache local.',
                style: TextStyle(color: colorScheme.onTertiaryContainer),
              ),
            ),
            TextButton(
              onPressed: onTentarNovamente,
              child: const Text('Atualizar'),
            ),
          ],
        ),
      ),
    );
  }
}
