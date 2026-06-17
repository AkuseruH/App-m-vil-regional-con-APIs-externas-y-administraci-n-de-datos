class EquipoFavorito {
  final String? id;
  final String nombreEquipo;
  final String? deporte;
  final String? liga;
  final String? region;
  final String? urlEscudo;
  final String usuarioId;
  final DateTime? createdAt;

  EquipoFavorito({
    this.id,
    required this.nombreEquipo,
    this.deporte,
    this.liga,
    this.region,
    this.urlEscudo,
    required this.usuarioId,
    this.createdAt,
  });

  factory EquipoFavorito.fromJson(Map<String, dynamic> json) {
    return EquipoFavorito(
      id: json['id'],
      nombreEquipo: json['nombre_equipo'],
      deporte: json['deporte'],
      liga: json['liga'],
      region: json['region'],
      urlEscudo: json['url_escudo'],
      usuarioId: json['usuario_id'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre_equipo': nombreEquipo,
      if (deporte != null) 'deporte': deporte,
      if (liga != null) 'liga': liga,
      if (region != null) 'region': region,
      if (urlEscudo != null) 'url_escudo': urlEscudo,
      'usuario_id': usuarioId,
    };
  }
}
