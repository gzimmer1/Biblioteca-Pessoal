import 'package:flutter/material.dart';
import 'screens/estatisticas_screen.dart';
import 'screens/home_screen.dart';
import 'screens/livro_form_screen.dart';
import 'screens/livros_screen.dart';

import 'utils/route_observer.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const BibliotecaApp());
}

class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minha Biblioteca',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4)),
        scaffoldBackgroundColor: const Color(0xFFF9F7FC),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      navigatorObservers: [routeObserver],
      initialRoute: '/',
      routes: {
        '/': (_) => const HomeScreen(),
        '/livros': (_) => const LivrosScreen(),
        '/novo-livro': (_) => const LivroFormScreen(),
        '/estatisticas': (_) => const EstatisticasScreen(),
      },
    );
  }
}
