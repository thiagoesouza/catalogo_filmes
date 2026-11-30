import 'dart:io';

import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/media_service.dart';

class FormularioFilmePage extends StatefulWidget {
  final Filme? filme;

  const FormularioFilmePage({super.key, this.filme});

  @override
  State<FormularioFilmePage> createState() => _FormularioFilmePageState();
}

class _FormularioFilmePageState extends State<FormularioFilmePage> {
  final _formKey = GlobalKey<FormState>();
  final _mediaService = MediaService();

  late final TextEditingController _tituloController;
  late final TextEditingController _diretorController;
  late final TextEditingController _generoController;
  late final TextEditingController _anoController;

  bool _assistido = false;
  String? _caminhoFoto;
  String? _avisoPermissao;

  bool get _editando => widget.filme != null;

  @override
  void initState() {
    super.initState();

    final filme = widget.filme;
    _tituloController = TextEditingController(text: filme?.titulo ?? '');
    _diretorController = TextEditingController(text: filme?.diretor ?? '');
    _generoController = TextEditingController(text: filme?.genero ?? '');
    _anoController = TextEditingController(text: filme?.ano.toString() ?? '');
    _assistido = filme?.assistido ?? false;
    _caminhoFoto = filme?.caminhoFoto;
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _diretorController.dispose();
    _generoController.dispose();
    _anoController.dispose();
    super.dispose();
  }

  Future<void> _tirarFoto() async {
    final resultado = await _mediaService.tirarFotoCamera();
    if (!mounted) return;

    if (resultado.permissao == ResultadoPermissaoMidia.concedida) {
      setState(() {
        _avisoPermissao = null;
        if (resultado.caminhoArquivo != null) {
          _caminhoFoto = resultado.caminhoArquivo;
        }
      });
      return;
    }

    if (resultado.permissao == ResultadoPermissaoMidia.negadaPermanentemente) {
      setState(() {
        _avisoPermissao = 'Permissão da câmera bloqueada. Você pode liberar nas configurações ou usar a galeria como alternativa.';
      });
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Permissão de câmera necessária'),
          content: const Text(
            'A permissão foi negada permanentemente. Deseja abrir as configurações do app ou escolher uma imagem da galeria?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continuar sem foto'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                _mediaService.abrirConfiguracoes();
              },
              child: const Text('Configurações'),
            ),
          ],
        ),
      );
      return;
    }

    setState(() {
      _avisoPermissao = 'Permissão da câmera negada. Alternativa: selecione uma imagem da galeria ou salve o filme sem foto.';
    });
  }

  Future<void> _escolherGaleria() async {
    final caminho = await _mediaService.escolherDaGaleria();
    if (!mounted || caminho == null) return;

    setState(() {
      _caminhoFoto = caminho;
      _avisoPermissao = null;
    });
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Verifique os campos obrigatórios acima.'),
        ),
      );
      return;
    }

    final filme = Filme(
      id: widget.filme?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: _tituloController.text.trim(),
      diretor: _diretorController.text.trim(),
      genero: _generoController.text.trim(),
      ano: int.parse(_anoController.text.trim()),
      assistido: _assistido,
      caminhoFoto: _caminhoFoto,
      capaUrl: widget.filme?.capaUrl,
    );

    Navigator.pop(context, filme);
  }

  String? _validarTexto(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Campo obrigatório';
    }
    return null;
  }

  String? _validarAno(String? valor) {
    if (valor == null || valor.trim().isEmpty) {
      return 'Informe o ano';
    }
    final ano = int.tryParse(valor);
    if (ano == null) {
      return 'Informe um ano válido';
    }
    final anoMaximo = DateTime.now().year + 5;
    if (ano < 1888 || ano > anoMaximo) {
      return 'Informe um ano entre 1888 e $anoMaximo';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar filme' : 'Novo filme')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _tituloController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Título'),
                  validator: _validarTexto,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _diretorController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Diretor'),
                  validator: _validarTexto,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _generoController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Gênero'),
                  validator: _validarTexto,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _anoController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(labelText: 'Ano'),
                  validator: _validarAno,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Filme assistido'),
                  value: _assistido,
                  onChanged: (valor) {
                    setState(() {
                      _assistido = valor;
                    });
                  },
                ),
                const Divider(height: 24),
                Text(
                  'Foto do ingresso ou capa (opcional)',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  'Privacidade: a imagem permanece salva apenas localmente no seu dispositivo e não é enviada para servidores externos.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _tirarFoto,
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Câmera'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _escolherGaleria,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galeria'),
                      ),
                    ),
                  ],
                ),
                if (_avisoPermissao != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _avisoPermissao!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                if (_caminhoFoto != null &&
                    File(_caminhoFoto!).existsSync()) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      File(_caminhoFoto!),
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() {
                        _caminhoFoto = null;
                      });
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remover foto'),
                  ),
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _salvar,
                  icon: const Icon(Icons.save),
                  label: Text(
                    _editando ? 'Salvar alterações' : 'Adicionar filme',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
