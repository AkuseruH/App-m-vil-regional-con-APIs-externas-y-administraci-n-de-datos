class NotaPersonal {
  final String? id;
  final String titulo;
  final String contenido;
  final String moduloReferencia;
  final String usuarioId;
  final DateTime? actualizadoAt;
  final DateTime? createdAt;

  NotaPersonal({
    this.id,
    required this.titulo,
    required this.contenido,
    required this.moduloReferencia,
    required this.usuarioId,
    this.actualizadoAt,
    this.createdAt,
  });

  factory NotaPersonal.fromJson(Map<String, dynamic> json) {
    return NotaPersonal(
      id: json['id'],
      titulo: json['titulo'],
      contenido: json['contenido'],
      moduloReferencia: json['modulo_referencia'],
      usuarioId: json['usuario_id'],
      actualizadoAt: json['actualizado_at'] != null ? DateTime.parse(json['actualizado_at']) : null,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'titulo': titulo,
      'contenido': contenido,
      'modulo_referencia': moduloReferencia,
      'usuario_id': usuarioId,
      if (actualizadoAt != null) 'actualizado_at': actualizadoAt!.toIso8601String(),
    };
  }
}
