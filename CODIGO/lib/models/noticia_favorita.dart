class NoticiaFavorita {
  final String? id;
  final String titulo;
  final String fuente;
  final String urlNoticia;
  final DateTime? fechaPublicacion;
  final String usuarioId;
  final DateTime? createdAt;

  NoticiaFavorita({
    this.id,
    required this.titulo,
    required this.fuente,
    required this.urlNoticia,
    this.fechaPublicacion,
    required this.usuarioId,
    this.createdAt,
  });

  factory NoticiaFavorita.fromJson(Map<String, dynamic> json) {
    return NoticiaFavorita(
      id: json['id'],
      titulo: json['titulo'],
      fuente: json['fuente'] ?? '',
      urlNoticia: json['url_noticia'] ?? '',
      fechaPublicacion: json['fecha_publicacion'] != null ? DateTime.parse(json['fecha_publicacion']) : null,
      usuarioId: json['usuario_id'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'titulo': titulo,
      'fuente': fuente,
      'url_noticia': urlNoticia,
      if (fechaPublicacion != null) 'fecha_publicacion': fechaPublicacion!.toIso8601String(),
      'usuario_id': usuarioId,
    };
  }
}
