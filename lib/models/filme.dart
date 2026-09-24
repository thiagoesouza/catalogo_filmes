class Filme {
  final String id;
  final String titulo;
  final String diretor;
  final String genero;
  final int ano;
  final bool assistido;

  const Filme({
    required this.id,
    required this.titulo,
    required this.diretor,
    required this.genero,
    required this.ano,
    required this.assistido,
  });

  Filme copyWith({
    String? id,
    String? titulo,
    String? diretor,
    String? genero,
    int? ano,
    bool? assistido,
  }) {
    return Filme(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      diretor: diretor ?? this.diretor,
      genero: genero ?? this.genero,
      ano: ano ?? this.ano,
      assistido: assistido ?? this.assistido,
    );
  }
}
