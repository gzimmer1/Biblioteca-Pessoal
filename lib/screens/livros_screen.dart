import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/livro_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/livro_card.dart';
import '../widgets/status_chip.dart';
import 'livro_form_screen.dart';

class LivrosScreen extends StatefulWidget {
  const LivrosScreen({super.key});

  @override
  State<LivrosScreen> createState() => _LivrosScreenState();
}

class _LivrosScreenState extends State<LivrosScreen> {
  final _search = TextEditingController();
  List<Livro> _livros = [];
  bool _carregando = true;
  String _filtro = 'Todos';

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    _carregar();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _carregar() async {
    if (!mounted) return;
    setState(() => _carregando = true);
    try {
      _livros = await LivroService.instance.carregarLivros();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao carregar livros: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  List<Livro> get _filtrados {
    final query = _search.text.toLowerCase();
    return _livros.where((livro) {
      final texto = '${livro.titulo} ${livro.autor}'.toLowerCase();
      final combinaTexto = texto.contains(query);
      final combinaFiltro = _filtro == 'Todos' || livro.status.label == _filtro;
      return combinaTexto && combinaFiltro;
    }).toList();
  }

  Future<void> _abrirDetalhes(Livro livro) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LivroDetailsScreen(livro: livro)),
    );
    if (mounted) await _carregar();
  }

  Future<void> _novoLivro() async {
    await Navigator.pushNamed(context, '/novo-livro');
    if (mounted) await _carregar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Minha biblioteca')),
      floatingActionButton: FloatingActionButton(
        onPressed: _novoLivro,
        child: const Icon(Icons.add),
      ),
      body: _carregando
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  child: TextField(
                    controller: _search,
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Pesquisar por título ou autor',
                    ),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(
                    children: [
                      'Todos',
                      ...StatusLeitura.values.map((status) => status.label),
                    ].map((filtro) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(filtro),
                          selected: _filtro == filtro,
                          onSelected: (_) => setState(() => _filtro = filtro),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                Expanded(
                  child: _filtrados.isEmpty
                      ? EmptyState(
                          title: _livros.isEmpty
                              ? 'Sua biblioteca está vazia'
                              : 'Nenhum livro encontrado',
                          message: _livros.isEmpty
                              ? 'Cadastre seu primeiro livro para começar.'
                              : 'Tente mudar a pesquisa ou o filtro.',
                          action: _livros.isEmpty
                              ? FilledButton.icon(
                                  onPressed: _novoLivro,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Cadastrar livro'),
                                )
                              : null,
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filtrados.length,
                          itemBuilder: (_, index) {
                            final livro = _filtrados[index];
                            return LivroCard(
                              livro: livro,
                              onTap: () => _abrirDetalhes(livro),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

class LivroDetailsScreen extends StatelessWidget {
  const LivroDetailsScreen({super.key, required this.livro});

  final Livro livro;

  Future<void> _excluir(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir livro?'),
        content: Text('“${livro.titulo}” será removido da biblioteca.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true && context.mounted) {
      await LivroService.instance.excluir(livro.id);
      if (context.mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do livro'),
        actions: [
          IconButton(
            onPressed: () => _excluir(context),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            livro.titulo,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(livro.autor, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          StatusChip(status: livro.status),
          const Divider(height: 32),
          _info('Gênero', livro.genero),
          _info('Ano de publicação', '${livro.anoPublicacao}'),
          _info(
            'Avaliação',
            livro.avaliacao == 0
                ? 'Sem avaliação'
                : '${livro.avaliacao.toStringAsFixed(1)} / 5',
          ),
          if (livro.observacoes.isNotEmpty) _info('Observações', livro.observacoes),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => LivroFormScreen(livro: livro),
                ),
              );
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(Icons.edit),
            label: const Text('Editar livro'),
          ),
        ],
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value),
        ],
      ),
    );
  }
}
