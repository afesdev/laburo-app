import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/models/paginated_response.dart';

class PublicacioneRepository {
  final ApiService _api;

  PublicacioneRepository(this._api);

  Future<PaginatedResponse<Publicacione>> getAll({int page = 1, int limit = 20, int? categoriaId, String? q}) async {
    final query = {'page': page.toString(), 'limit': limit.toString()};
    if (categoriaId != null) query['categoria_id'] = categoriaId.toString();
    if (q != null) query['q'] = q;
    final res = await _api.get('/publicaciones', query: query, auth: false);
    return PaginatedResponse.fromJson(res, Publicacione.fromJson);
  }

  Future<PaginatedResponse<Publicacione>> getByProfesional(int profesionalId, {int page = 1, int limit = 20}) async {
    final res = await _api.get('/publicaciones', query: {
      'profesional_id': profesionalId.toString(),
      'page': page.toString(),
      'limit': limit.toString(),
    }, auth: false);
    return PaginatedResponse.fromJson(res, Publicacione.fromJson);
  }

  Future<Publicacione> getById(int id) async {
    final res = await _api.get('/publicaciones/$id', auth: false);
    return Publicacione.fromJson(res);
  }

  Future<Publicacione> create(Map<String, dynamic> data) async {
    final res = await _api.post('/publicaciones', body: data);
    return Publicacione.fromJson(res);
  }

  Future<Publicacione> update(int id, Map<String, dynamic> data) async {
    final res = await _api.patch('/publicaciones/$id', body: data);
    return Publicacione.fromJson(res);
  }

  Future<void> delete(int id) async {
    await _api.delete('/publicaciones/$id');
  }

  Future<String> uploadPhoto(String filePath) async {
    final res = await _api.uploadFile('/uploads/publicaciones', filePath: filePath);
    return res['url'] as String;
  }
}
