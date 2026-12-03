import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/livro_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/livro_card.dart';

class LivrosScreen extends StatefulWidget {
  const LivrosScreen({super.key});
  @override State<LivrosScreen> createState() => _LivrosScreenState();
}

class _LivrosScreenState extends State<LivrosScreen> {
  Future<List<Livro>> _future = LivroService.instance.carregarLivros();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Minha biblioteca')),
        body: FutureBuilder<List<Livro>>(
          future: _future,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            final livros = snapshot.data ?? [];
            if (livros.isEmpty) return const EmptyState(title: 'Sua biblioteca está vazia', message: 'Cadastre seu primeiro livro para começar.');
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: livros.length,
              itemBuilder: (_, index) => LivroCard(livro: livros[index], onTap: () {}),
            );
          },
        ),
      );
}
