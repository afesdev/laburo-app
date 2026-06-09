class PrecioReferencial {
  final int id;
  final int servicioId;
  final double precioMin;
  final double? precioMax;
  final String moneda;
  final String? descripcionPrecio;

  PrecioReferencial({
    required this.id,
    required this.servicioId,
    required this.precioMin,
    this.precioMax,
    required this.moneda,
    this.descripcionPrecio,
  });

  factory PrecioReferencial.fromJson(Map<String, dynamic> json) =>
      PrecioReferencial(
        id: json['id'] as int,
        servicioId: json['servicio_id'] as int,
        precioMin: (json['precio_min'] as num).toDouble(),
        precioMax: (json['precio_max'] as num?)?.toDouble(),
        moneda: json['moneda'] as String? ?? 'COP',
        descripcionPrecio: json['descripcion_precio'] as String?,
      );
}
