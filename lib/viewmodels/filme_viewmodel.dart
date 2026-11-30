import 'package:flutter/foundation.dart';

import '../models/filme.dart';
import '../repositories/filme_repository.dart';

enum EstadoTela { loading, success, empty, error }

class FilmeViewModel extends ChangeNotifier {
  final FilmeRepository _repository;

  FilmeViewModel({FilmeRepository? repository})
    : _repository = repository ?? FilmeRepository();

  EstadoTela _estado = EstadoTela.loading;
  List<Filme> _filmes = [];
  String? _mensagemErro;
  bool _usandoCache = false;

  // Estado da busca na API externa
  EstadoTela _estadoBuscaApi = EstadoTela.empty;
  List<Filme> _resultadosApi = [];
  String? _erroBuscaApi;

  EstadoTela get estado => _estado;
  List<Filme> get filmes => List.unmodifiable(_filmes);
  String? get mensagemErro => _mensagemErro;
  bool get usandoCache => _usandoCache;

  EstadoTela get estadoBuscaApi => _estadoBuscaApi;
  List<Filme> get resultadosApi => List.unmodifiable(_resultadosApi);
  String? get erroBuscaApi => _erroBuscaApi;

  Future<void> carregarFilmes(String uid) async {
    _estado = EstadoTela.loading;
    _mensagemErro = null;
    notifyListeners();

    try {
      final resultado = await _repository.carregarFilmes(uid);
      _filmes = resultado.filmes;
      _usandoCache = resultado.origemCache;
      _estado = _filmes.isEmpty ? EstadoTela.empty : EstadoTela.success;
    } catch (e) {
      _usandoCache = false;
      _mensagemErro = 'Não foi possível carregar seu catálogo.';
      _estado = EstadoTela.error;
    }

    notifyListeners();
  }

  Future<void> adicionarFilme(String uid, Filme filme) async {
    await _repository.adicionarFilme(uid, filme);
    _filmes = [..._filmes, filme]..sort((a, b) => a.titulo.compareTo(b.titulo));
    _usandoCache = false;
    _estado = EstadoTela.success;
    await _repository.atualizarCacheLocal(uid, _filmes);
    notifyListeners();
  }

  Future<void> atualizarFilme(String uid, Filme filme) async {
    await _repository.atualizarFilme(uid, filme);
    _filmes = _filmes.map((f) => f.id == filme.id ? filme : f).toList()
      ..sort((a, b) => a.titulo.compareTo(b.titulo));
    _usandoCache = false;
    await _repository.atualizarCacheLocal(uid, _filmes);
    notifyListeners();
  }

  Future<void> excluirFilme(String uid, String filmeId) async {
    await _repository.excluirFilme(uid, filmeId);
    _filmes = _filmes.where((f) => f.id != filmeId).toList();
    _estado = _filmes.isEmpty ? EstadoTela.empty : EstadoTela.success;
    await _repository.atualizarCacheLocal(uid, _filmes);
    notifyListeners();
  }

  Future<void> buscarNaApi(String termo) async {
    _estadoBuscaApi = EstadoTela.loading;
    _erroBuscaApi = null;
    notifyListeners();

    try {
      final lista = await _repository.buscarFilmesNaApi(termo);
      _resultadosApi = lista;
      _estadoBuscaApi = lista.isEmpty ? EstadoTela.empty : EstadoTela.success;
    } catch (e) {
      _resultadosApi = [];
      _erroBuscaApi = e.toString().replaceFirst('Exception: ', '');
      _estadoBuscaApi = EstadoTela.error;
    }

    notifyListeners();
  }

  void limparEstado() {
    _filmes = [];
    _usandoCache = false;
    _mensagemErro = null;
    _estado = EstadoTela.loading;
    notifyListeners();
  }
}
