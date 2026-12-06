import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/livro.dart';

class OperacaoPersistencia<T> {
  const OperacaoPersistencia({
    required this.dado,
    required this.persistido,
    this.aviso,
  });

  final T? dado;
  final bool persistido;
  final String? aviso;
}

class LivroService {
  LivroService._();

  static final LivroService instance = LivroService._();
  static const _storageKey = 'biblioteca_livros';

  List<Livro> _cache = [];
  bool _cacheCarregado = false;

  Future<List<Livro>> carregarLivros() async {
    if (_cacheCarregado) return List.unmodifiable(_cache);

    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final list = jsonDecode(raw) as List<dynamic>;
        _cache = list
            .map((item) => Livro.fromJson(Map<String, dynamic>.from(item)))
            .toList();
      }
    } catch (error, stackTrace) {
      debugPrint('Falha ao carregar livros: $error\n$stackTrace');
      _cache = [];
    }

    _cacheCarregado = true;
    return List.unmodifiable(_cache);
  }

  Future<OperacaoPersistencia<Null>> _persistir(List<Livro> livros) async {
    _cache = List<Livro>.from(livros);
    _cacheCarregado = true;

    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded = jsonEncode(
        _cache.map((livro) => livro.toJson()).toList(),
      );
      final saved = await preferences.setString(_storageKey, encoded);
      if (!saved) {
        return const OperacaoPersistencia<Null>(
          dado: null,
          persistido: false,
          aviso: 'Livro mantido nesta sessão, mas não foi persistido.',
        );
      }
      return const OperacaoPersistencia<Null>(dado: null, persistido: true);
    } catch (error, stackTrace) {
      debugPrint('Falha ao persistir livros: $error\n$stackTrace');
      return const OperacaoPersistencia<Null>(
        dado: null,
        persistido: false,
        aviso: 'Livro mantido nesta sessão, mas não foi persistido.',
      );
    }
  }

  Future<OperacaoPersistencia<Livro>> adicionar({
    required String titulo,
    required String autor,
    required String genero,
    required int anoPublicacao,
    required StatusLeitura status,
    required double avaliacao,
    required String observacoes,
  }) async {
    final livros = await carregarLivros();
    final livro = Livro(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      titulo: titulo,
      autor: autor,
      genero: genero,
      anoPublicacao: anoPublicacao,
      status: status,
      avaliacao: avaliacao,
      observacoes: observacoes,
    );
    final result = await _persistir([...livros, livro]);
    return OperacaoPersistencia<Livro>(
      dado: livro,
      persistido: result.persistido,
      aviso: result.aviso,
    );
  }

  Future<OperacaoPersistencia<Null>> atualizar(Livro atualizado) async {
    final livros = await carregarLivros();
    final novos = livros
        .map((livro) => livro.id == atualizado.id ? atualizado : livro)
        .toList();
    return _persistir(novos);
  }

  Future<OperacaoPersistencia<Null>> excluir(String id) async {
    final livros = await carregarLivros();
    return _persistir(livros.where((livro) => livro.id != id).toList());
  }
}
