import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/data/models/login_response.dart';

class AuthRepository {
  final ApiService _api;

  AuthRepository(this._api);

  Future<LoginResponse> login(String email, String password) async {
    final res = await _api.post('/auth/login', body: {
      'email': email,
      'password': password,
    }, auth: false);
    final data = LoginResponse.fromJson(res);
    await _api.saveToken(data.accessToken);
    return data;
  }

  Future<LoginResponse> register(
      String nombre, String email, String password, String telefono, String rol) async {
    final res = await _api.post('/auth/register', body: {
      'nombre_completo': nombre,
      'email': email,
      'password': password,
      'telefono': telefono,
      'rol': rol,
    }, auth: false);
    final data = LoginResponse.fromJson(res);
    await _api.saveToken(data.accessToken);
    return data;
  }

  Future<Map<String, dynamic>> getProfile() async {
    final res = await _api.get('/auth/profile');
    return res as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    return _api.patch('/auth/profile', body: data);
  }

  Future<Map<String, dynamic>> updateProfessionalProfile(Map<String, dynamic> data) async {
    return _api.patch('/auth/profile/profesional', body: data);
  }

  Future<void> toggleVisibilidadUbicacion(int ubicacionId, bool visible) async {
    await _api.patch(
      '/auth/profile/profesional/ubicaciones/$ubicacionId/visibilidad',
      body: {'visible_en_mapa': visible},
    );
  }

  Future<Map<String, dynamic>> uploadPhoto(String filePath, {String folder = 'profesionales'}) async {
    return _api.uploadFile('/uploads/$folder', filePath: filePath);
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    return _api.post('/auth/forgot-password', body: {
      'email': email,
    }, auth: false);
  }

  Future<Map<String, dynamic>> resetPassword(String token, String password) async {
    return _api.post('/auth/reset-password', body: {
      'token': token,
      'password': password,
    }, auth: false);
  }

  Future<void> logout() async {
    await _api.deleteToken();
  }

  Future<bool> isLoggedIn() async {
    final token = await _api.getToken();
    return token != null;
  }
}
