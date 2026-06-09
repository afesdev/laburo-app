import 'categoria.dart';
import 'usuario.dart';
import 'servicio.dart';
import 'horario.dart';
import 'ubicacione.dart';
import 'enlace_profesional.dart';
import 'verificacione.dart';
import 'publicacione.dart';

class Profesional {
  final int id;
  final int usuarioId;
  final int categoriaId;
  final String? descripcionPerfil;
  final String? fotoPerfilUrl;
  final String ciudad;
  final Categoria? categoria;
  final Usuario? usuario;
  final List<Servicio>? servicios;
  final List<Horario>? horariosAtencion;
  final List<Ubicacione>? ubicaciones;
  final List<EnlaceProfesional>? enlacesProfesionales;
  final Verificacione? verificacion;
  final List<Publicacione>? publicaciones;

  Profesional({
    required this.id,
    required this.usuarioId,
    required this.categoriaId,
    this.descripcionPerfil,
    this.fotoPerfilUrl,
    required this.ciudad,
    this.categoria,
    this.usuario,
    this.servicios,
    this.horariosAtencion,
    this.ubicaciones,
    this.enlacesProfesionales,
    this.verificacion,
    this.publicaciones,
  });

  factory Profesional.fromJson(Map<String, dynamic> json) => Profesional(
        id: json['id'] as int,
        usuarioId: json['usuario_id'] as int,
        categoriaId: json['categoria_id'] as int,
        descripcionPerfil: json['descripcion_perfil'] as String?,
        fotoPerfilUrl: json['foto_perfil_url'] as String?,
        ciudad: json['ciudad'] as String,
        categoria: json['categoria'] != null
            ? Categoria.fromJson(json['categoria'] as Map<String, dynamic>)
            : null,
        usuario: json['usuario'] != null
            ? Usuario.fromJson(json['usuario'] as Map<String, dynamic>)
            : null,
        servicios: (json['servicios'] as List?)?.map((e) => Servicio.fromJson(e)).toList(),
        horariosAtencion: (json['horariosAtencion'] as List?)?.map((e) => Horario.fromJson(e)).toList(),
        ubicaciones: (json['ubicaciones'] as List?)?.map((e) => Ubicacione.fromJson(e)).toList(),
        enlacesProfesionales: (json['enlacesProfesionales'] as List?)
            ?.map((e) => EnlaceProfesional.fromJson(e))
            .toList(),
        verificacion: json['verificacion'] != null
            ? Verificacione.fromJson(json['verificacion'] as Map<String, dynamic>)
            : null,
        publicaciones: (json['publicaciones'] as List?)
            ?.map((e) => Publicacione.fromJson(e))
            .toList(),
      );
}
