import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/models/paginated_response.dart';

class FavoritoRepository {
  final ApiService _api;

  FavoritoRepository(this._api);

  Future<PaginatedResponse<Profesional>> getByCliente(int clienteId, {int page = 1, int limit = 20}) async {
    final res = await _api.get('/favoritos/$clienteId', query: {
      'page': page.toString(),
      'limit': limit.toString(),
    });
    return PaginatedResponse.fromJson(res, (json) => Profesional.fromJson(json['profesional']));
  }

  Future<void> add(int clienteId, int profesionalId) async {
    await _api.post('/favoritos', body: {
      'cliente_id': clienteId,
      'profesional_id': profesionalId,
    });
  }

  Future<void> remove(int clienteId, int profesionalId) async {
    await _api.delete('/favoritos/$clienteId/$profesionalId');
  }
}
