import '../models/filme.dart';
import '../services/filme_api_service.dart';
import '../services/filme_cache_service.dart';
import '../services/firestore_service.dart';

class ResultadoCarregamento {
  final List<Filme> filmes;
  final bool origemCache;

  const ResultadoCarregamento({
    required this.filmes,
    required this.origemCache,
  });
}

class FilmeRepository {
  final FirestoreService _firestoreService;
  final FilmeCacheService _cacheService;
  final FilmeApiService _apiService;

  FilmeRepository({
    FirestoreService? firestoreService,
    FilmeCacheService? cacheService,
    FilmeApiService? apiService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _cacheService = cacheService ?? FilmeCacheService(),
       _apiService = apiService ?? FilmeApiService();

  Future<ResultadoCarregamento> carregarFilmes(String uid) async {
    try {
      final filmesOnline = await _firestoreService.listarFilmes(uid);
      await _cacheService.salvarCache(uid, filmesOnline);
      return ResultadoCarregamento(filmes: filmesOnline, origemCache: false);
    } catch (_) {
      final filmesCache = await _cacheService.lerCache(uid);
      if (filmesCache.isNotEmpty) {
        return ResultadoCarregamento(filmes: filmesCache, origemCache: true);
      }
      rethrow;
    }
  }

  Future<void> adicionarFilme(String uid, Filme filme) async {
    await _firestoreService.salvarFilme(uid, filme);
  }

  Future<void> atualizarFilme(String uid, Filme filme) async {
    await _firestoreService.atualizarFilme(uid, filme);
  }

  Future<void> excluirFilme(String uid, String filmeId) async {
    await _firestoreService.excluirFilme(uid, filmeId);
  }

  Future<void> atualizarCacheLocal(String uid, List<Filme> filmes) async {
    await _cacheService.salvarCache(uid, filmes);
  }

  Future<List<Filme>> buscarFilmesNaApi(String termo) {
    return _apiService.buscarFilmesOnline(termo);
  }
}
