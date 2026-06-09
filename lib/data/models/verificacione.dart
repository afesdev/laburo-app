class Verificacione {
  final int? id;
  final String estado;
  final String tipoDocumento;
  final String? documentoUrl;
  final String? documentoTraseroUrl;
  final String? selfieUrl;
  final String? notasAdmin;
  final DateTime? fechaSolicitud;
  final DateTime? fechaResolucion;
  // Campos del profesional (presentes cuando el backend hace JOIN)
  final String? profesionalNombre;
  final String? profesionalEmail;

  Verificacione({
    this.id,
    required this.estado,
    required this.tipoDocumento,
    this.documentoUrl,
    this.documentoTraseroUrl,
    this.selfieUrl,
    this.notasAdmin,
    this.fechaSolicitud,
    this.fechaResolucion,
    this.profesionalNombre,
    this.profesionalEmail,
  });

  factory Verificacione.fromJson(Map<String, dynamic> json) {
    final prof = json['profesional'] as Map<String, dynamic>?;
    final usuario = prof?['usuario'] as Map<String, dynamic>?;
    return Verificacione(
      id: json['id'] as int?,
      estado: json['estado'] as String,
      tipoDocumento: json['tipo_documento'] as String,
      documentoUrl: json['documento_url'] as String?,
      documentoTraseroUrl: json['documento_trasero_url'] as String?,
      selfieUrl: json['selfie_url'] as String?,
      notasAdmin: json['notas_admin'] as String?,
      fechaSolicitud: json['fecha_solicitud'] != null
          ? DateTime.tryParse(json['fecha_solicitud'] as String)
          : null,
      fechaResolucion: json['fecha_resolucion'] != null
          ? DateTime.tryParse(json['fecha_resolucion'] as String)
          : null,
      profesionalNombre: usuario?['nombre_completo'] as String?,
      profesionalEmail: usuario?['email'] as String?,
    );
  }

  bool get esVerificado => estado == 'aprobado';
  bool get esPendiente => estado == 'pendiente';
  bool get esRechazado => estado == 'rechazado';

  String get estadoLabel {
    switch (estado) {
      case 'aprobado':
        return 'Aprobada';
      case 'rechazado':
        return 'Rechazada';
      default:
        return 'Pendiente';
    }
  }
}
