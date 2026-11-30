import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService;

  AuthViewModel({AuthService? authService})
    : _authService = authService ?? AuthService();

  bool _carregando = false;
  String? _erro;

  bool get carregando => _carregando;
  String? get erro => _erro;
  User? get usuarioAtual => _authService.currentUser;
  Stream<User?> get estadoAutenticacao => _authService.authStateChanges;

  Future<bool> entrar(String email, String senha) async {
    return _executar(() => _authService.entrar(email: email, senha: senha));
  }

  Future<bool> cadastrar(String email, String senha) async {
    return _executar(() => _authService.cadastrar(email: email, senha: senha));
  }

  Future<void> sair() async {
    await _authService.sair();
    notifyListeners();
  }

  void limparErro() {
    _erro = null;
    notifyListeners();
  }

  Future<bool> _executar(Future<User?> Function() acao) async {
    _carregando = true;
    _erro = null;
    notifyListeners();

    try {
      await acao();
      _carregando = false;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _carregando = false;
      _erro = _traduzirErroFirebase(e.code);
      notifyListeners();
      return false;
    } catch (_) {
      _carregando = false;
      _erro = 'Erro inesperado ao autenticar. Tente novamente.';
      notifyListeners();
      return false;
    }
  }

  String _traduzirErroFirebase(String code) {
    switch (code) {
      case 'invalid-email':
        return 'E-mail inválido.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'email-already-in-use':
        return 'Este e-mail já está cadastrado.';
      case 'weak-password':
        return 'A senha deve ter pelo menos 6 caracteres.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      default:
        return 'Falha na autenticação ($code).';
    }
  }
}
