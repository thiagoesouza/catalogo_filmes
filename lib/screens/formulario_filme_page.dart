import 'package:flutter/material.dart';

import '../models/filme.dart';

class FormularioFilmePage extends StatefulWidget {
  final Filme? filme;

  const FormularioFilmePage({super.key, this.filme});

  @override
  State<FormularioFilmePage> createState() => _FormularioFilmePageState();
}

class _FormularioFilmePageState extends State<FormularioFilmePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _tituloController;
  late final TextEditingController _diretorController;
  late final TextEditingController _generoController;
  late final TextEditingController _anoController;

  bool _assistido = false;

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
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _diretorController.dispose();
    _generoController.dispose();
    _anoController.dispose();

    super.dispose();
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final filme = Filme(
      id: widget.filme?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: _tituloController.text.trim(),
      diretor: _diretorController.text.trim(),
      genero: _generoController.text.trim(),
      ano: int.parse(_anoController.text.trim()),
      assistido: _assistido,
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

    if (ano < 1888 || ano > DateTime.now().year) {
      return 'Informe um ano entre 1888 e ${DateTime.now().year}';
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
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validarTexto,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _diretorController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Diretor',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validarTexto,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _generoController,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Gênero',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validarTexto,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _anoController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Ano',
                    border: OutlineInputBorder(),
                  ),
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
