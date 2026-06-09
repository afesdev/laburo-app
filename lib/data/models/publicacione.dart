import 'profesional.dart';

class Publicacione {
  final int id;
  final int profesionalId;
  final String titulo;
  final String? descripcion;
  final String? imagenUrl;
  final String? videoUrl;
  final DateTime? fechaCreacion;
  final Profesional? profesional;
  final List<String>? fotos;
  final int likesCount;
  final bool userLiked;
  final double promedioResenas;
  final int totalResenas;

  Publicacione({
    required this.id,
    required this.profesionalId,
    required this.titulo,
    this.descripcion,
    this.imagenUrl,
    this.videoUrl,
    this.fechaCreacion,
    this.profesional,
    this.fotos,
    this.likesCount = 0,
    this.userLiked = false,
    this.promedioResenas = 0,
    this.totalResenas = 0,
  });

  factory Publicacione.fromJson(Map<String, dynamic> json) {
    final listFotos = (json['fotos'] as List?)
        ?.map((e) => (e as Map<String, dynamic>)['imagen_url'] as String)
        .toList();

    return Publicacione(
      id: json['id'] as int,
      profesionalId: json['profesional_id'] as int? ??
          (json['profesional'] as Map<String, dynamic>?)?['id'] as int? ??
          0,
      titulo: json['titulo'] as String,
      descripcion: json['descripcion'] as String?,
      imagenUrl: json['imagen_url'] as String?,
      videoUrl: json['video_url'] as String?,
      fechaCreacion: json['fecha_creacion'] != null
          ? DateTime.tryParse(json['fecha_creacion'] as String)?.toLocal()
          : null,
      profesional: json['profesional'] != null
          ? Profesional.fromJson(json['profesional'] as Map<String, dynamic>)
          : null,
      fotos: listFotos,
      likesCount: json['likes_count'] as int? ?? 0,
      userLiked: json['user_liked'] as bool? ?? false,
      promedioResenas: (json['promedio_resenas'] as num?)?.toDouble() ?? 0,
      totalResenas: json['total_resenas'] as int? ?? 0,
    );
  }
}
