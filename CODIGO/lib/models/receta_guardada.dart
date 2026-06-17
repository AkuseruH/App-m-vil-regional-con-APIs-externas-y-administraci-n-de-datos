class RecetaGuardada {
  final String? id;
  final String nombreReceta;
  final String? ingredientes;
  final String? preparacion;
  final String? urlImagen;
  final String usuarioId;
  final DateTime? createdAt;

  RecetaGuardada({
    this.id,
    required this.nombreReceta,
    this.ingredientes,
    this.preparacion,
    this.urlImagen,
    required this.usuarioId,
    this.createdAt,
  });

  factory RecetaGuardada.fromJson(Map<String, dynamic> json) {
    return RecetaGuardada(
      id: json['id'],
      nombreReceta: json['nombre_receta'],
      ingredientes: json['ingredientes'],
      preparacion: json['preparacion'],
      urlImagen: json['url_imagen'],
      usuarioId: json['usuario_id'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre_receta': nombreReceta,
      if (ingredientes != null) 'ingredientes': ingredientes,
      if (preparacion != null) 'preparacion': preparacion,
      if (urlImagen != null) 'url_imagen': urlImagen,
      'usuario_id': usuarioId,
    };
  }
}
