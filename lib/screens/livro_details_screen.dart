import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/livro_service.dart';
import '../widgets/status_chip.dart';
import 'livro_form_screen.dart';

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
      final resultado = await LivroService.instance.excluir(livro.id);
      if (context.mounted) Navigator.pop(context, resultado.aviso ?? 'Livro excluído!');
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
              final mensagem = await Navigator.push<String>(
                context,
                MaterialPageRoute(
                  builder: (_) => LivroFormScreen(livro: livro),
                ),
              );
              if (context.mounted) Navigator.pop(context, mensagem);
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
