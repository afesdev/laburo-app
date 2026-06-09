import 'usuario.dart';

class Resena {
  final int id;
  final int puntuacion;
  final String? comentario;
  final DateTime? fechaCreacion;
  final Usuario? cliente;
  final int? publicacionId;

  Resena({
    required this.id,
    required this.puntuacion,
    this.comentario,
    this.fechaCreacion,
    this.cliente,
    this.publicacionId,
  });

  factory Resena.fromJson(Map<String, dynamic> json) => Resena(
        id: json['id'] as int,
        puntuacion: json['puntuacion'] as int,
        comentario: json['comentario'] as String?,
        fechaCreacion: json['fecha_creacion'] != null
            ? DateTime.tryParse(json['fecha_creacion'] as String)?.toLocal()
            : null,
        cliente: json['cliente'] != null
            ? Usuario.fromJson(json['cliente'] as Map<String, dynamic>)
            : null,
        publicacionId: json['publicacion_id'] as int?,
      );
}
