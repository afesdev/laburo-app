import 'usuario.dart';

class LoginResponse {
  final String accessToken;
  final Usuario usuario;

  LoginResponse({required this.accessToken, required this.usuario});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        accessToken: json['access_token'] as String,
        usuario: Usuario.fromJson(json['usuario'] as Map<String, dynamic>),
      );
}
