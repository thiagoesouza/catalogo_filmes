import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/catalago_page.dart';
import 'screens/login_page.dart';
import 'theme/app_theme.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'viewmodels/filme_viewmodel.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CatalogoFilmesApp());
}

class CatalogoFilmesApp extends StatelessWidget {
  const CatalogoFilmesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => FilmeViewModel()),
      ],
      child: MaterialApp(
        title: 'Catálogo de Filmes',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const _RotaAutenticacao(),
      ),
    );
  }
}

class _RotaAutenticacao extends StatelessWidget {
  const _RotaAutenticacao();

  @override
  Widget build(BuildContext context) {
    final authVm = context.read<AuthViewModel>();

    return StreamBuilder<User?>(
      stream: authVm.estadoAutenticacao,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const CatalogoPage();
        }

        return const LoginPage();
      },
    );
  }
}
