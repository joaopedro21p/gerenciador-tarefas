class Tarefa {
  final int? id;
  final String titulo;
  final String descricao;
  final bool concluida;

  const Tarefa({
    this.id,
    required this.titulo,
    this.descricao = '',
    this.concluida = false,
  });

  factory Tarefa.fromJson(Map<String, dynamic> json) => Tarefa(
        id: json['id'] as int?,
        titulo: (json['titulo'] ?? '') as String,
        descricao: (json['descricao'] ?? '') as String,
        concluida: (json['concluida'] ?? false) as bool,
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'titulo': titulo,
        'descricao': descricao,
        'concluida': concluida,
      };

  Tarefa copyWith({String? titulo, String? descricao, bool? concluida}) => Tarefa(
        id: id,
        titulo: titulo ?? this.titulo,
        descricao: descricao ?? this.descricao,
        concluida: concluida ?? this.concluida,
      );
}
