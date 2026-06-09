import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/models/paginated_response.dart';
import 'package:oficiosapp/data/models/servicio.dart';

class ProfesionalRepository {
  final ApiService _api;

  ProfesionalRepository(this._api);

  Future<PaginatedResponse<Profesional>> getAll({
    int page = 1,
    int limit = 20,
    String? q,
    String? ciudad,
    int? categoria,
  }) async {
    final query = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (q != null) query['q'] = q;
    if (ciudad != null) query['ciudad'] = ciudad;
    if (categoria != null) query['categoria'] = categoria.toString();
    final res = await _api.get('/profesionales', query: query, auth: false);
    return PaginatedResponse.fromJson(res, Profesional.fromJson);
  }

  Future<Profesional> getById(int id) async {
    final res = await _api.get('/profesionales/$id', auth: false);
    return Profesional.fromJson(res);
  }

  Future<List<Map<String, dynamic>>> getFrequentCities() async {
    final res = await _api.get('/profesionales/ciudades-frecuentes', auth: false);
    return (res['data'] as List?)?.cast<Map<String, dynamic>>() ?? [];
  }

  Future<PaginatedResponse<Profesional>> getNearby({
    required double lat,
    required double lng,
    double radioKm = 20,
    int page = 1,
    int limit = 50,
  }) async {
    final query = <String, String>{
      'lat': lat.toString(),
      'lng': lng.toString(),
      'radio_km': radioKm.toString(),
      'page': page.toString(),
      'limit': limit.toString(),
    };
    final res = await _api.get('/profesionales/cerca', query: query, auth: false);
    return PaginatedResponse.fromJson(res, Profesional.fromJson);
  }

  Future<Servicio> addServicio(int profesionalId, Map<String, dynamic> data) async {
    final res = await _api.post('/profesionales/$profesionalId/servicios', body: data);
    return Servicio.fromJson(res);
  }

  Future<Servicio> updateServicio(int servicioId, Map<String, dynamic> data) async {
    final res = await _api.patch('/profesionales/servicios/$servicioId', body: data);
    return Servicio.fromJson(res);
  }

  Future<void> removeServicio(int servicioId) async {
    await _api.delete('/profesionales/servicios/$servicioId');
  }
}
