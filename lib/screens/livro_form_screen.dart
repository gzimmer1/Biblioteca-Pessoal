import 'package:flutter/material.dart';

import '../models/livro.dart';
import '../services/livro_service.dart';

class LivroFormScreen extends StatefulWidget {
  const LivroFormScreen({super.key, this.livro});

  final Livro? livro;

  @override
  State<LivroFormScreen> createState() => _LivroFormScreenState();
}

class _LivroFormScreenState extends State<LivroFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titulo;
  late final TextEditingController _autor;
  late final TextEditingController _genero;
  late final TextEditingController _ano;
  late final TextEditingController _observacoes;

  StatusLeitura _status = StatusLeitura.queroLer;
  double _avaliacao = 0;
  bool _salvando = false;

  bool get _editando => widget.livro != null;

  @override
  void initState() {
    super.initState();
    final livro = widget.livro;
    _titulo = TextEditingController(text: livro?.titulo ?? '');
    _autor = TextEditingController(text: livro?.autor ?? '');
    _genero = TextEditingController(text: livro?.genero ?? '');
    _ano = TextEditingController(text: livro?.anoPublicacao.toString() ?? '');
    _observacoes = TextEditingController(text: livro?.observacoes ?? '');
    _status = livro?.status ?? StatusLeitura.queroLer;
    _avaliacao = livro?.avaliacao ?? 0;
  }

  @override
  void dispose() {
    _titulo.dispose();
    _autor.dispose();
    _genero.dispose();
    _ano.dispose();
    _observacoes.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
    return null;
  }

  String? _validarAno(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
    final ano = int.tryParse(value);
    if (ano == null || ano < 0 || ano > DateTime.now().year) {
      return 'Informe um ano válido';
    }
    return null;
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);

    try {
      if (_editando) {
        await LivroService.instance.atualizar(
          widget.livro!.copyWith(
            titulo: _titulo.text.trim(),
            autor: _autor.text.trim(),
            genero: _genero.text.trim(),
            anoPublicacao: int.parse(_ano.text),
            status: _status,
            avaliacao: _avaliacao,
            observacoes: _observacoes.text.trim(),
          ),
        );
      } else {
        await LivroService.instance.adicionar(
          titulo: _titulo.text.trim(),
          autor: _autor.text.trim(),
          genero: _genero.text.trim(),
          anoPublicacao: int.parse(_ano.text),
          status: _status,
          avaliacao: _avaliacao,
          observacoes: _observacoes.text.trim(),
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editando ? 'Livro atualizado!' : 'Livro cadastrado!')),
      );
      Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Não foi possível salvar: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editando ? 'Editar livro' : 'Novo livro')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _titulo,
              decoration: const InputDecoration(labelText: 'Título'),
              validator: _obrigatorio,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _autor,
              decoration: const InputDecoration(labelText: 'Autor'),
              validator: _obrigatorio,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _genero,
              decoration: const InputDecoration(labelText: 'Gênero'),
              validator: _obrigatorio,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _ano,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Ano de publicação'),
              validator: _validarAno,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<StatusLeitura>(
              value: _status,
              decoration: const InputDecoration(labelText: 'Status de leitura'),
              items: StatusLeitura.values
                  .map(
                    (status) => DropdownMenuItem(
                      value: status,
                      child: Text(status.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
            const SizedBox(height: 14),
            Text(
              _avaliacao == 0
                  ? 'Avaliação: sem avaliação'
                  : 'Avaliação: ${_avaliacao.toStringAsFixed(1)} / 5',
            ),
            Slider(
              value: _avaliacao,
              min: 0,
              max: 5,
              divisions: 10,
              label: _avaliacao.toStringAsFixed(1),
              onChanged: (value) => setState(() => _avaliacao = value),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _observacoes,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Observações (opcional)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _salvando ? null : _salvar,
              icon: _salvando
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(_salvando ? 'Salvando...' : 'Salvar livro'),
            ),
          ],
        ),
      ),
    );
  }
}
