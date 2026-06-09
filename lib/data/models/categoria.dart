class Categoria {
  final int id;
  final String nombre;
  final String? descripcion;
  final String? iconoUrl;

  Categoria({
    required this.id,
    required this.nombre,
    this.descripcion,
    this.iconoUrl,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) => Categoria(
        id: json['id'] as int,
        nombre: json['nombre'] as String,
        descripcion: json['descripcion'] as String?,
        iconoUrl: json['icono_url'] as String?,
      );
}
