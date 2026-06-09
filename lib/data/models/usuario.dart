import 'profesional.dart';

class Usuario {
  final int id;
  final String nombreCompleto;
  final String email;
  final String telefono;
  final String rol;
  final String? estado;
  final DateTime? fechaRegistro;
  final Profesional? profesional;
  final String? fotoPerfilUrl;

  Usuario({
    required this.id,
    required this.nombreCompleto,
    required this.email,
    required this.telefono,
    required this.rol,
    this.estado,
    this.fechaRegistro,
    this.profesional,
    this.fotoPerfilUrl,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        id: json['id'] as int,
        nombreCompleto: json['nombre_completo'] as String,
        email: json['email'] as String,
        telefono: json['telefono'] as String,
        rol: json['rol'] as String,
        estado: json['estado'] as String?,
        fechaRegistro: json['fecha_registro'] != null
            ? DateTime.tryParse(json['fecha_registro'] as String)?.toLocal()
            : null,
        profesional: json['profesional'] != null
            ? Profesional.fromJson(json['profesional'] as Map<String, dynamic>)
            : null,
        fotoPerfilUrl: json['foto_perfil_url'] as String?,
      );
}
