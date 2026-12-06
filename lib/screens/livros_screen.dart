import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/livro_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/livro_card.dart';
import '../widgets/status_chip.dart';
import 'livro_form_screen.dart';
import 'livro_details_screen.dart';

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
  String _ordenacao = 'Título';

  @override
  void initState() {
    super.initState();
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
      _ordenar();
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
    final result = _livros.where((livro) {
      final texto = '${livro.titulo} ${livro.autor}'.toLowerCase();
      final combinaTexto = texto.contains(query);
      final combinaFiltro = _filtro == 'Todos' || livro.status.label == _filtro;
      return combinaTexto && combinaFiltro;
    }).toList();
    result.sort((a, b) => _ordenacao == 'Autor'
        ? a.autor.toLowerCase().compareTo(b.autor.toLowerCase())
        : a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase()));
    return result;
  }

  void _ordenar() {
    if (mounted) setState(() {});
  }

  Future<void> _abrirDetalhes(Livro livro) async {
    final mensagem = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => LivroDetailsScreen(livro: livro)),
    );
    if (mounted) {
      await _carregar();
      if (mensagem != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
      }
    }
  }

  Future<void> _novoLivro() async {
    final mensagem = await Navigator.pushNamed<String>(context, '/novo-livro');
    if (mounted) {
      await _carregar();
      if (mensagem != null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
      }
    }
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
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Pesquisar por título ou autor',
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: DropdownButtonFormField<String>(
                    value: _ordenacao,
                    decoration: const InputDecoration(labelText: 'Ordenar por'),
                    items: const [
                      DropdownMenuItem(value: 'Título', child: Text('Título')),
                      DropdownMenuItem(value: 'Autor', child: Text('Autor')),
                    ],
                    onChanged: (value) => setState(() => _ordenacao = value ?? 'Título'),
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
