enum StatusLeitura { queroLer, lendo, concluido }

extension StatusLeituraLabel on StatusLeitura {
  String get label {
    switch (this) {
      case StatusLeitura.queroLer:
        return 'Quero ler';
      case StatusLeitura.lendo:
        return 'Lendo';
      case StatusLeitura.concluido:
        return 'Concluído';
    }
  }
}

class Livro {
  const Livro({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.genero,
    required this.anoPublicacao,
    required this.status,
    required this.avaliacao,
    required this.observacoes,
  });

  final String id;
  final String titulo;
  final String autor;
  final String genero;
  final int anoPublicacao;
  final StatusLeitura status;
  final double avaliacao;
  final String observacoes;

  Livro copyWith({
    String? titulo,
    String? autor,
    String? genero,
    int? anoPublicacao,
    StatusLeitura? status,
    double? avaliacao,
    String? observacoes,
  }) => Livro(
        id: id,
        titulo: titulo ?? this.titulo,
        autor: autor ?? this.autor,
        genero: genero ?? this.genero,
        anoPublicacao: anoPublicacao ?? this.anoPublicacao,
        status: status ?? this.status,
        avaliacao: avaliacao ?? this.avaliacao,
        observacoes: observacoes ?? this.observacoes,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'autor': autor,
        'genero': genero,
        'anoPublicacao': anoPublicacao,
        'status': status.name,
        'avaliacao': avaliacao,
        'observacoes': observacoes,
      };

  factory Livro.fromJson(Map<String, dynamic> json) => Livro(
        id: json['id'] as String,
        titulo: json['titulo'] as String,
        autor: json['autor'] as String,
        genero: json['genero'] as String,
        anoPublicacao: json['anoPublicacao'] as int,
        status: StatusLeitura.values.firstWhere(
          (item) => item.name == json['status'],
          orElse: () => StatusLeitura.queroLer,
        ),
        avaliacao: (json['avaliacao'] as num).toDouble(),
        observacoes: json['observacoes'] as String? ?? '',
      );
}
