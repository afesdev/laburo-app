class EnlaceProfesional {
  final int id;
  final String plataforma;
  final String url;

  EnlaceProfesional({required this.id, required this.plataforma, required this.url});

  factory EnlaceProfesional.fromJson(Map<String, dynamic> json) => EnlaceProfesional(
        id: json['id'] as int,
        plataforma: json['plataforma'] as String,
        url: json['url'] as String,
      );
}
