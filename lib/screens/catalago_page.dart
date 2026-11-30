import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/filme.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/filme_viewmodel.dart';
import '../widgets/banner_offline.dart';
import '../widgets/estado_vazio.dart';
import 'buscar_api_page.dart';
import 'detalhes_filme_page.dart';
import 'formulario_filme_page.dart';

class CatalogoPage extends StatefulWidget {
  const CatalogoPage({super.key});

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _carregar();
    });
  }

  Future<void> _carregar() async {
    final uid = context.read<AuthViewModel>().usuarioAtual?.uid;
    if (uid == null) return;
    await context.read<FilmeViewModel>().carregarFilmes(uid);
  }

  Future<void> _adicionarFilme() async {
    final uid = context.read<AuthViewModel>().usuarioAtual?.uid;
    if (uid == null) return;

    final novoFilme = await Navigator.push<Filme>(
      context,
      MaterialPageRoute(builder: (context) => const FormularioFilmePage()),
    );

    if (novoFilme == null || !mounted) return;

    try {
      await context.read<FilmeViewModel>().adicionarFilme(uid, novoFilme);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Não foi possível salvar o filme. Verifique sua conexão.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _abrirDetalhes(Filme filme) async {
    final uid = context.read<AuthViewModel>().usuarioAtual?.uid;
    if (uid == null) return;

    final resultado = await Navigator.push<Object>(
      context,
      MaterialPageRoute(builder: (context) => DetalhesFilmePage(filme: filme)),
    );

    if (resultado == null || !mounted) return;

    final vm = context.read<FilmeViewModel>();
    try {
      if (resultado is Filme) {
        await vm.atualizarFilme(uid, resultado);
      } else if (resultado is String) {
        await vm.excluirFilme(uid, resultado);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao sincronizar alteração com o Firestore.'),
          ),
        );
      }
    }
  }

  Future<void> _sair() async {
    context.read<FilmeViewModel>().limparEstado();
    await context.read<AuthViewModel>().sair();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<FilmeViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meu Catálogo'),
        actions: [
          IconButton(
            tooltip: 'Buscar filmes online (API)',
            icon: const Icon(Icons.public),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const BuscarApiPage()),
              );
            },
          ),
          IconButton(
            tooltip: 'Atualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _carregar,
          ),
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _sair,
          ),
        ],
      ),
      body: Column(
        children: [
          if (vm.usandoCache) BannerOffline(onTentarNovamente: _carregar),
          Expanded(child: _construirCorpo(vm)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _adicionarFilme,
        tooltip: 'Adicionar filme',
        icon: const Icon(Icons.add),
        label: const Text('Adicionar'),
      ),
    );
  }

  Widget _construirCorpo(FilmeViewModel vm) {
    switch (vm.estado) {
      case EstadoTela.loading:
        return const Center(child: CircularProgressIndicator());
      case EstadoTela.error:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 64),
                const SizedBox(height: 12),
                Text(
                  vm.mensagemErro ?? 'Erro ao carregar catálogo.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _carregar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        );
      case EstadoTela.empty:
        return EstadoVazio(onAdicionar: _adicionarFilme);
      case EstadoTela.success:
        return RefreshIndicator(
          onRefresh: _carregar,
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: vm.filmes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final filme = vm.filmes[index];

              return Semantics(
                button: true,
                label: 'Abrir detalhes do filme \${filme.titulo}',
                child: Card(
                  child: ListTile(
                    onTap: () => _abrirDetalhes(filme),
                    leading: _construirMiniatura(filme),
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
        );
    }
  }

  Widget _construirMiniatura(Filme filme) {
    if (filme.caminhoFoto != null && File(filme.caminhoFoto!).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.file(
          File(filme.caminhoFoto!),
          width: 44,
          height: 56,
          fit: BoxFit.cover,
        ),
      );
    }
    if (filme.capaUrl != null && filme.capaUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          filme.capaUrl!,
          width: 44,
          height: 56,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              Icon(filme.assistido ? Icons.check_circle : Icons.movie_outlined),
        ),
      );
    }
    return Icon(filme.assistido ? Icons.check_circle : Icons.movie_outlined);
  }
}
