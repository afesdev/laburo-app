import 'package:oficiosapp/data/models/usuario.dart';
import 'package:oficiosapp/data/services/api_service.dart';

class UsuarioRepository {
  final ApiService _api;
  UsuarioRepository(this._api);

  Future<List<Usuario>> listar() async {
    final res = await _api.get('/usuarios?limit=500');
    final data = res is Map ? res['data'] : res;
    return (data as List).map((e) => Usuario.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Usuario> obtener(int id) async {
    final res = await _api.get('/usuarios/$id');
    return Usuario.fromJson(res as Map<String, dynamic>);
  }

  Future<void> eliminar(int id) async {
    await _api.delete('/usuarios/$id');
  }
}
