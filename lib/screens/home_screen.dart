import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/livro_service.dart';
import '../widgets/statistic_card.dart';
import '../utils/route_observer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  Future<List<Livro>> _livros = LivroService.instance.carregarLivros();
  bool _rotaObservada = false;

  Future<void> _recarregar() async {
    if (!mounted) return;
    final livros = await LivroService.instance.carregarLivros();
    if (!mounted) return;
    setState(() => _livros = Future.value(livros));
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (!_rotaObservada && route is ModalRoute<dynamic>) {
      routeObserver.subscribe(this, route);
      _rotaObservada = true;
    }
  }

  @override
  void didPopNext() {
    _recarregar();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Minha Biblioteca'),
        actions: [
          IconButton(
            tooltip: 'Estatísticas',
            onPressed: () => Navigator.pushNamed(context, '/estatisticas'),
            icon: const Icon(Icons.bar_chart),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<List<Livro>>(
          future: _livros,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Erro ao carregar dados: ${snapshot.error}'));
            }
            final livros = snapshot.data ?? [];
            final concluidos = livros.where((l) => l.status == StatusLeitura.concluido).length;
            final lendo = livros.where((l) => l.status == StatusLeitura.lendo).length;
            return RefreshIndicator(
              onRefresh: _recarregar,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                  const SizedBox(height: 12),
                  StatisticCard(label: 'Em andamento', value: '$lendo', icon: Icons.auto_stories),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () async { final mensagem = await Navigator.pushNamed<String>(context, '/novo-livro'); if (mounted) { await _recarregar(); if (mensagem != null) _mostrarMensagem(mensagem); } },
                    icon: const Icon(Icons.add),
                    label: const Text('Cadastrar livro'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async { await Navigator.pushNamed(context, '/livros'); if (mounted) await _recarregar(); },
                    icon: const Icon(Icons.library_books),
                    label: const Text('Ver minha biblioteca'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
