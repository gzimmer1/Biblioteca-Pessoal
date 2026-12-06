class LivroValidators {
  const LivroValidators._();

  static String? obrigatorio(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
    return null;
  }

  static String? ano(String? value) {
    if (value == null || value.trim().isEmpty) return 'Campo obrigatório';
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < 1 || parsed > DateTime.now().year) {
      return 'Informe um ano válido';
    }
    return null;
  }
}
