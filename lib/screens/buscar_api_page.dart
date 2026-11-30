import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/filme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/filme_viewmodel.dart';

class BuscarApiPage extends StatefulWidget {
  const BuscarApiPage({super.key});

  @override
  State<BuscarApiPage> createState() => _BuscarApiPageState();
}

class _BuscarApiPageState extends State<BuscarApiPage> {
  final _buscaController = TextEditingController(text: 'Matrix');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FilmeViewModel>().buscarNaApi(_buscaController.text);
    });
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _importarFilme(Filme filme) async {
    final uid = context.read<AuthViewModel>().usuarioAtual?.uid;
    if (uid == null) return;

    try {
      await context.read<FilmeViewModel>().adicionarFilme(uid, filme);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('"${filme.titulo}" adicionado ao catálogo!')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Erro ao salvar filme no Firestore. Verifique a conexão.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FilmeViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Buscar filmes online')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscaController,
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      labelText: 'Pesquisar título (API iTunes)',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onSubmitted: (valor) => vm.buscarNaApi(valor),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: () => vm.buscarNaApi(_buscaController.text),
                  child: const Text('Buscar'),
                ),
              ],
            ),
          ),
          Expanded(child: _construirCorpo(vm)),
        ],
      ),
    );
  }

  Widget _construirCorpo(FilmeViewModel vm) {
    switch (vm.estadoBuscaApi) {
      case EstadoTela.loading:
        return const Center(child: CircularProgressIndicator());
      case EstadoTela.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.wifi_off, size: 56),
                const SizedBox(height: 12),
                Text(
                  vm.erroBuscaApi ?? 'Erro ao consultar o serviço Web.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => vm.buscarNaApi(_buscaController.text),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        );
      case EstadoTela.empty:
        return const Center(
          child: Text('Nenhum filme encontrado para essa busca.'),
        );
      case EstadoTela.success:
        return ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: vm.resultadosApi.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final filme = vm.resultadosApi[index];
            return Card(
              child: ListTile(
                leading: filme.capaUrl != null
                    ? Image.network(
                        filme.capaUrl!,
                        width: 44,
                        height: 60,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(Icons.movie),
                      )
                    : const Icon(Icons.movie),
                title: Text(filme.titulo),
                subtitle: Text(
                  '${filme.diretor} • ${filme.genero} • ${filme.ano}',
                ),
                trailing: IconButton(
                  tooltip: 'Importar para meu catálogo',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => _importarFilme(filme),
                ),
              ),
            );
          },
        );
    }
  }
}
