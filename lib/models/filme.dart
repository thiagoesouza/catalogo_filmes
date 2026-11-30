import 'dart:convert';

class Filme {
  final String id;
  final String titulo;
  final String diretor;
  final String genero;
  final int ano;
  final bool assistido;
  final String? caminhoFoto;
  final String? capaUrl;

  const Filme({
    required this.id,
    required this.titulo,
    required this.diretor,
    required this.genero,
    required this.ano,
    required this.assistido,
    this.caminhoFoto,
    this.capaUrl,
  });

  Filme copyWith({
    String? id,
    String? titulo,
    String? diretor,
    String? genero,
    int? ano,
    bool? assistido,
    String? caminhoFoto,
    String? capaUrl,
  }) {
    return Filme(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      diretor: diretor ?? this.diretor,
      genero: genero ?? this.genero,
      ano: ano ?? this.ano,
      assistido: assistido ?? this.assistido,
      caminhoFoto: caminhoFoto ?? this.caminhoFoto,
      capaUrl: capaUrl ?? this.capaUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'diretor': diretor,
      'genero': genero,
      'ano': ano,
      'assistido': assistido,
      'caminhoFoto': caminhoFoto,
      'capaUrl': capaUrl,
    };
  }

  factory Filme.fromMap(Map<String, dynamic> map, {String? docId}) {
    return Filme(
      id: docId ?? map['id']?.toString() ?? '',
      titulo: map['titulo']?.toString() ?? '',
      diretor: map['diretor']?.toString() ?? '',
      genero: map['genero']?.toString() ?? '',
      ano: (map['ano'] is int)
          ? map['ano'] as int
          : int.tryParse(map['ano']?.toString() ?? '') ?? 2000,
      assistido: map['assistido'] == true,
      caminhoFoto: map['caminhoFoto']?.toString(),
      capaUrl: map['capaUrl']?.toString(),
    );
  }

  factory Filme.fromItunesJson(Map<String, dynamic> json) {
    final releaseDate = json['releaseDate']?.toString() ?? '';
    final anoExtraido = releaseDate.length >= 4
        ? int.tryParse(releaseDate.substring(0, 4)) ?? DateTime.now().year
        : DateTime.now().year;

    return Filme(
      id:
          json['trackId']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      titulo: json['trackName']?.toString() ?? 'Sem título',
      diretor: json['artistName']?.toString() ?? 'Desconhecido',
      genero: json['primaryGenreName']?.toString() ?? 'Geral',
      ano: anoExtraido,
      assistido: false,
      capaUrl: json['artworkUrl100']?.toString(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory Filme.fromJson(String source) =>
      Filme.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
