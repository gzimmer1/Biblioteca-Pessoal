# Biblioteca Pessoal

Aplicativo Flutter para cadastrar, organizar e acompanhar livros pessoais em uma biblioteca digital simples.

## Integrantes

- **Pedro Lopes**
- **Gustavo Zimmer**

## Problema, público-alvo e objetivo

Quem gosta de ler costuma registrar livros em anotações espalhadas, planilhas ou aplicativos que não atendem às suas necessidades. A Biblioteca Pessoal reúne esses registros em um único lugar e permite acompanhar o que a pessoa deseja ler, está lendo ou já concluiu.

O público-alvo são leitores que desejam organizar sua coleção pessoal, consultar informações dos livros e acompanhar seu progresso de leitura. O objetivo do projeto é oferecer cadastro, consulta, edição, exclusão, filtros e estatísticas sem depender de uma conta ou de um serviço externo.

## Funcionalidades

- Cadastro de livros com título, autor, gênero, ano, status, avaliação e observações;
- Validação de campos obrigatórios e do ano de publicação;
- Status `Quero ler`, `Lendo` e `Concluído`;
- Edição e exclusão de livros;
- Pesquisa por título ou autor;
- Filtro por status de leitura;
- Ordenação por título ou autor;
- Tela de detalhes do livro;
- Indicadores de total, livros concluídos e livros em andamento;
- Persistência local dos dados;
- Mensagens de sucesso e falha nas operações de persistência;
- Tela de estatísticas;
- Gráficos por status e gênero;
- Gráfico de livros concluídos por autor;
- Testes básicos dos validadores e do serviço de livros;
- Atualização automática dos indicadores ao retornar de cadastro, edição ou biblioteca.

## Tecnologias e pacotes

- **Flutter:** desenvolvimento multiplataforma e interface;
- **Dart:** linguagem do projeto;
- **Material 3:** componentes e tema visual;
- **shared_preferences 2.2.3:** persistência local;
- **fl_chart 0.68.0:** gráficos da tela de estatísticas;
- **flutter_test:** testes automatizados;
- **flutter_lints 3.0.0:** regras de análise estática.

As versões das dependências estão declaradas em `pubspec.yaml`. O arquivo `pubspec.lock` registra a resolução das dependências utilizada no ambiente de desenvolvimento.

## Plataforma e versão do Flutter

A demonstração principal foi planejada para **Flutter Web** usando o Chrome. O projeto também pode ser executado no **Android**.

Use Flutter 3.16 ou superior, com Dart compatível com a restrição declarada em `pubspec.yaml`:

```text
Dart >=3.2.0 <4.0.0
```

Confira o ambiente instalado com:

```bash
flutter --version
flutter doctor
```

## Como obter e executar

Clone o repositório ou baixe o projeto. Entre na pasta que contém `pubspec.yaml` e execute:

```bash
flutter clean
flutter pub get
flutter analyze
flutter test
```

Para executar no Chrome com uma porta fixa:

```bash
flutter run -d chrome --web-hostname localhost --web-port 5000
```

No Flutter Web, mantenha a mesma origem, o mesmo navegador e a mesma porta para consultar os dados já salvos. Por exemplo, `http://localhost:5000` e `http://localhost:5001` usam armazenamentos diferentes.

Não há dependência de dispositivo físico, API externa, servidor próprio ou serviço restrito. As funcionalidades podem ser testadas no Linux ou no Chrome. A persistência é local e não exige credenciais de demonstração.

## Acesso a dados e persistência

A alternativa escolhida foi o armazenamento local com `shared_preferences`. O `LivroService` transforma a lista de livros em JSON e salva esse conteúdo com a chave `biblioteca_livros`.

No Chrome os dados ficam no ficam no Local Storage da origem do aplicativo.

A aplicação possui tratamento de falhas de carregamento e salvamento. Se a persistência falhar, o usuário recebe uma mensagem informando que o livro foi mantido apenas na sessão atual.

Não existem credenciais de demonstração, tokens ou chaves privadas no projeto.

## Estrutura do projeto

```text
lib/
├── main.dart
├── models/
│   └── livro.dart
├── services/
│   ├── livro_service.dart
│   └── estatisticas_service.dart
├── screens/
│   ├── home_screen.dart
│   ├── livros_screen.dart
│   ├── livro_form_screen.dart
│   ├── livro_details_screen.dart
│   └── estatisticas_screen.dart
├── utils/
│   ├── livro_validators.dart
│   └── route_observer.dart
└── widgets/
    ├── empty_state.dart
    ├── livro_card.dart
    ├── statistic_card.dart
    └── status_chip.dart

test/
├── livro_validators_test.dart
└── livro_service_test.dart

docs/
├── fluxo-telas.png
├── arquitetura.png
└── imagens/
    └── biblioteca.png
    └── detalhes.png
    └── estatisticas.png
    └── formulario.png
    └── tela-inicial.png
```

Os modelos representam os dados. Os serviços concentram persistência e cálculos. As telas coordenam a navegação e as interações. Os widgets reúnem componentes reutilizáveis.

## Prints das principais telas

### Tela inicial

![Tela inicial](docs/imagens/tela-inicial.png)

### Formulário de cadastro

![Formulário de cadastro](docs/imagens/formulario.png)

### Biblioteca

![Biblioteca](docs/imagens/biblioteca.png)

### Detalhes do livro

![Detalhes do livro](docs/imagens/detalhes.png)

### Estatísticas

![Estatísticas](docs/imagens/estatisticas.png)

## Diagrama de fluxo de telas

![Fluxo de telas](docs/fluxo-telas.png)

O fluxo apresenta a tela inicial, a biblioteca, o formulário, os detalhes, a edição, a exclusão e a tela de estatísticas.

## Diagrama de arquitetura

![Arquitetura](docs/arquitetura.png)

O diagrama mostra a separação entre modelos, serviços, telas, widgets e armazenamento local.

## Recurso adicional: gráficos interativos

O recurso adicional é a tela de estatísticas com gráficos interativos produzidos com `fl_chart`.

A tela apresenta a quantidade de livros por status, a distribuição por gênero e a quantidade de livros concluídos por autor. Os dados são carregados pelo `LivroService` e agrupados pelo `EstatisticasService`. O usuário pode cadastrar ou alterar livros e voltar à tela de estatísticas para consultar os valores atualizados.

O gráfico por autor considera somente livros com status `Concluído`. Isso permite observar quais autores aparecem com maior frequência entre os livros já lidos.

Referências utilizadas:

- [Documentação do pacote fl_chart](https://pub.dev/packages/fl_chart);
- [Documentação do pacote shared_preferences](https://pub.dev/packages/shared_preferences);
- [Documentação oficial do Flutter](https://docs.flutter.dev/).

## Testes

Execute:

```bash
flutter test
```

Os testes incluídos verificam regras dos validadores e operações básicas do `LivroService`, como cadastro e exclusão usando valores simulados do `SharedPreferences`.

## Limitações conhecidas

- Os dados ficam disponíveis somente no dispositivo, perfil do navegador e origem em que foram cadastrados;
- A aplicação não sincroniza livros entre computadores ou navegadores;
- A exclusão de um livro não possui recuperação;
- O aplicativo não possui autenticação nem contas de usuário;
- As capturas de tela dependem da execução local da demonstração;
- O armazenamento local não substitui um banco de dados para uso multiusuário;
- Não existe integração com API externa ou importação automática de catálogos.

## Vídeo da demonstração

- https://youtu.be/ozg1qCAiSoc