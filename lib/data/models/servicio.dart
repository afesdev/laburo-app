import 'precio_referencial.dart';

class Servicio {
  final int id;
  final int profesionalId;
  final String nombre;
  final String? descripcion;
  final int? duracionEstimadaMin;
  final List<PrecioReferencial> precios;

  Servicio({
    required this.id,
    required this.profesionalId,
    required this.nombre,
    this.descripcion,
    this.duracionEstimadaMin,
    this.precios = const [],
  });

  factory Servicio.fromJson(Map<String, dynamic> json) => Servicio(
        id: json['id'] as int,
        profesionalId: json['profesional_id'] as int,
        nombre: json['nombre'] as String,
        descripcion: json['descripcion'] as String?,
        duracionEstimadaMin: json['duracion_estimada_min'] as int?,
        precios: (json['preciosReferenciales'] as List? ?? [])
            .map((p) => PrecioReferencial.fromJson(p))
            .toList(),
      );
}
