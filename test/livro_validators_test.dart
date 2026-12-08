import 'package:flutter_test/flutter_test.dart';
import 'package:biblioteca_pessoal/utils/livro_validators.dart';

void main() {
  test('valida campos obrigatórios', () {
    expect(LivroValidators.obrigatorio(''), 'Campo obrigatório');
    expect(LivroValidators.obrigatorio('Livro'), isNull);
  });

  test('valida ano dentro do intervalo permitido', () {
    expect(LivroValidators.ano('0'), 'Informe um ano válido');
    expect(LivroValidators.ano('2020'), isNull);
  });
}
