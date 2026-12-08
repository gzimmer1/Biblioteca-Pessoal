import '../models/livro.dart';

class EstatisticasService {
  const EstatisticasService._();

  static Map<StatusLeitura, int> porStatus(List<Livro> livros) {
    return {
      for (final status in StatusLeitura.values)
        status: livros.where((livro) => livro.status == status).length,
    };
  }

  static Map<String, int> porGenero(List<Livro> livros) {
    return _agrupar(livros, (livro) => livro.genero);
  }

  static Map<String, int> porAutor(List<Livro> livros) {
    return _agrupar(
      livros.where((livro) => livro.status == StatusLeitura.concluido).toList(),
      (livro) => livro.autor,
    );
  }

  static double mediaAvaliacao(List<Livro> livros) {
    if (livros.isEmpty) return 0;
    return livros.map((livro) => livro.avaliacao).reduce((a, b) => a + b) / livros.length;
  }

  static Map<String, int> _agrupar(List<Livro> livros, String Function(Livro) chave) {
    final result = <String, int>{};
    for (final livro in livros) {
      final key = chave(livro);
      result[key] = (result[key] ?? 0) + 1;
    }
    return result;
  }
}
