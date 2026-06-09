class Denuncia {
  final int id;
  final String? tipo;
  final int? referenciaId;
  final String motivo;
  final String? descripcion;
  final String estado;
  final String? notasAdmin;
  final DateTime? fechaCreacion;
  final DateTime? fechaResolucion;
  final String? denuncianteNombre;
  final String? profesionalNombre;

  Denuncia({
    required this.id,
    this.tipo,
    this.referenciaId,
    required this.motivo,
    this.descripcion,
    this.estado = 'pendiente',
    this.notasAdmin,
    this.fechaCreacion,
    this.fechaResolucion,
    this.denuncianteNombre,
    this.profesionalNombre,
  });

  bool get esPendiente => estado == 'pendiente';
  bool get esResuelto => estado == 'resuelto';

  factory Denuncia.fromJson(Map<String, dynamic> json) {
    final denunciante = json['denunciante'] as Map<String, dynamic>?;
    final profesional = json['profesional'] as Map<String, dynamic>?;
    final profUsuario = profesional?['usuario'] as Map<String, dynamic>?;
    return Denuncia(
      id: json['id'] as int,
      tipo: json['tipo'] as String?,
      referenciaId: json['referencia_id'] as int?,
      motivo: json['motivo'] as String? ?? '',
      descripcion: json['descripcion'] as String?,
      estado: json['estado'] as String? ?? 'pendiente',
      notasAdmin: json['notas_admin'] as String?,
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.tryParse(json['fecha_creacion'] as String)?.toLocal()
          : null,
      fechaResolucion: json['fecha_resolucion'] != null
          ? DateTime.tryParse(json['fecha_resolucion'] as String)?.toLocal()
          : null,
      denuncianteNombre: denunciante?['nombre_completo'] as String?,
      profesionalNombre: profUsuario?['nombre_completo'] as String?,
    );
  }
}
