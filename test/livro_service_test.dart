import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:biblioteca_pessoal/models/livro.dart';
import 'package:biblioteca_pessoal/services/livro_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('realiza cadastro e exclusão de livro', () async {
    final service = LivroService.instance;
    final resultado = await service.adicionar(
      titulo: 'Livro de teste',
      autor: 'Autor de teste',
      genero: 'Teste',
      anoPublicacao: 2020,
      status: StatusLeitura.concluido,
      avaliacao: 4,
      observacoes: '',
    );
    expect((await service.carregarLivros()).any((livro) => livro.id == resultado.dado!.id), isTrue);
    await service.excluir(resultado.dado!.id);
    expect((await service.carregarLivros()).any((livro) => livro.id == resultado.dado!.id), isFalse);
  });
}
