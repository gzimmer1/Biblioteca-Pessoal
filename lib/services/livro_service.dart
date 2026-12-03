import '../models/livro.dart';

class LivroService {
  LivroService._();
  static final LivroService instance = LivroService._();

  final List<Livro> _livros = [
    const Livro(
      id: '1',
      titulo: 'O Hobbit',
      autor: 'J. R. R. Tolkien',
      genero: 'Fantasia',
      anoPublicacao: 1937,
      status: StatusLeitura.concluido,
      avaliacao: 5,
      observacoes: 'Livro inicial de demonstração.',
    ),
  ];

  Future<List<Livro>> carregarLivros() async => List.unmodifiable(_livros);

  Future<Livro> adicionar({
    required String titulo,
    required String autor,
    required String genero,
    required int anoPublicacao,
    required StatusLeitura status,
    required double avaliacao,
    required String observacoes,
  }) async {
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
    _livros.add(livro);
    return livro;
  }

  Future<void> atualizar(Livro livro) async {
    final index = _livros.indexWhere((item) => item.id == livro.id);
    if (index >= 0) _livros[index] = livro;
  }

  Future<void> excluir(String id) async {
    _livros.removeWhere((livro) => livro.id == id);
  }
}
