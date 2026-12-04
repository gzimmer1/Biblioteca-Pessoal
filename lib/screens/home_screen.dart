import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/livro_service.dart';
import '../widgets/statistic_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<Livro>> _livros = LivroService.instance.carregarLivros();

  void _recarregar() {
    if (!mounted) return;
    final future = LivroService.instance.carregarLivros();
    setState(() { _livros = future; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Minha Biblioteca')),
        body: FutureBuilder<List<Livro>>(
          future: _livros,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final livros = snapshot.data ?? [];
            final concluidos = livros.where((l) => l.status == StatusLeitura.concluido).length;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Olá, leitor!', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Acompanhe sua biblioteca em um só lugar.'),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(child: StatisticCard(label: 'Livros', value: '${livros.length}', icon: Icons.menu_book)),
                  const SizedBox(width: 12),
                  Expanded(child: StatisticCard(label: 'Concluídos', value: '$concluidos', icon: Icons.check_circle)),
                ]),
                const SizedBox(height: 28),
                FilledButton.icon(onPressed: () async { await Navigator.pushNamed(context, '/novo-livro'); if (mounted) _recarregar(); }, icon: const Icon(Icons.add), label: const Text('Cadastrar livro')),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async { await Navigator.pushNamed(context, '/livros'); if (mounted) _recarregar(); },
                  icon: const Icon(Icons.library_books),
                  label: const Text('Ver minha biblioteca'),
                ),
              ],
            );
          },
        ),
      );
}
