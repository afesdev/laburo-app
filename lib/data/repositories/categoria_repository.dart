import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/data/models/categoria.dart';

class CategoriaRepository {
  final ApiService _api;

  CategoriaRepository(this._api);

  Future<List<Categoria>> getAll({int page = 1, int limit = 50}) async {
    final res = await _api.get('/categorias', query: {
      'page': page.toString(),
      'limit': limit.toString(),
    }, auth: false);
    return (res['data'] as List).map((e) => Categoria.fromJson(e)).toList();
  }
}
