class CiudadConsultada {
  final String? id;
  final String nombreCiudad;
  final String? pais;
  final double? latitud;
  final double? longitud;
  final String usuarioId;
  final DateTime? createdAt;

  CiudadConsultada({
    this.id,
    required this.nombreCiudad,
    this.pais,
    this.latitud,
    this.longitud,
    required this.usuarioId,
    this.createdAt,
  });

  factory CiudadConsultada.fromJson(Map<String, dynamic> json) {
    return CiudadConsultada(
      id: json['id'],
      nombreCiudad: json['nombre_ciudad'],
      pais: json['pais'],
      latitud: json['latitud'] != null ? (json['latitud'] as num).toDouble() : null,
      longitud: json['longitud'] != null ? (json['longitud'] as num).toDouble() : null,
      usuarioId: json['usuario_id'],
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nombre_ciudad': nombreCiudad,
      if (pais != null) 'pais': pais,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      'usuario_id': usuarioId,
    };
  }
}
