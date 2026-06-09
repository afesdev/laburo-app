class Horario {
  final int diaSemana;
  final String horaApertura;
  final String horaCierre;
  final bool activo;

  Horario({
    required this.diaSemana,
    required this.horaApertura,
    required this.horaCierre,
    this.activo = true,
  });

  factory Horario.fromJson(Map<String, dynamic> json) => Horario(
        diaSemana: json['dia_semana'] as int,
        horaApertura: _stripSeconds(json['hora_apertura'] as String),
        horaCierre: _stripSeconds(json['hora_cierre'] as String),
        activo: json['activo'] as bool? ?? true,
      );

  static String _stripSeconds(String t) =>
      t.length >= 8 ? t.substring(0, 5) : t;

  String get diaSemanaNombre {
    const dias = ['', 'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return dias[diaSemana];
  }
}
