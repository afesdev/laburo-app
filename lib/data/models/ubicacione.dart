class Ubicacione {
  final int id;
  final String direccion;
  final String ciudad;
  final String? estado;
  final String pais;
  final double? latitud;
  final double? longitud;
  final bool esPrincipal;
  final bool visibleEnMapa;

  Ubicacione({
    required this.id,
    required this.direccion,
    required this.ciudad,
    this.estado,
    required this.pais,
    this.latitud,
    this.longitud,
    required this.esPrincipal,
    this.visibleEnMapa = true,
  });

  factory Ubicacione.fromJson(Map<String, dynamic> json) => Ubicacione(
        id: json['id'] as int,
        direccion: json['direccion'] as String,
        ciudad: json['ciudad'] as String,
        estado: json['estado'] as String?,
        pais: json['pais'] as String,
        latitud: (json['latitud'] as num?)?.toDouble(),
        longitud: (json['longitud'] as num?)?.toDouble(),
        esPrincipal: json['es_principal'] as bool,
        visibleEnMapa: json['visible_en_mapa'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'direccion': direccion,
        'ciudad': ciudad,
        if (estado != null) 'estado': estado,
        'pais': pais,
        if (latitud != null) 'latitud': latitud,
        if (longitud != null) 'longitud': longitud,
        'es_principal': esPrincipal,
        'visible_en_mapa': visibleEnMapa,
      };

  Ubicacione copyWith({bool? visibleEnMapa}) => Ubicacione(
        id: id,
        direccion: direccion,
        ciudad: ciudad,
        estado: estado,
        pais: pais,
        latitud: latitud,
        longitud: longitud,
        esPrincipal: esPrincipal,
        visibleEnMapa: visibleEnMapa ?? this.visibleEnMapa,
      );
}
