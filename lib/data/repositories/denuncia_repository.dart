import 'package:oficiosapp/data/models/denuncia.dart';
import 'package:oficiosapp/data/services/api_service.dart';

class DenunciaRepository {
  final ApiService _api;

  DenunciaRepository(this._api);

  Future<void> reportar({
    required String tipo,
    required int referenciaId,
    required String motivo,
    String? descripcion,
  }) async {
    await _api.post('/denuncias', body: {
      'tipo': tipo,
      'referencia_id': referenciaId,
      'motivo': motivo,
      if (descripcion != null && descripcion.isNotEmpty) 'descripcion': descripcion,
    });
  }

  // ── Admin ──────────────────────────────────────────────────────────────────

  Future<List<Denuncia>> listar() async {
    final res = await _api.get('/denuncias?limit=500');
    final data = res is Map ? res['data'] : res;
    return (data as List).map((e) => Denuncia.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Denuncia> resolver(int id, String estado, {String? notasAdmin}) async {
    final body = <String, dynamic>{'estado': estado};
    if (notasAdmin != null && notasAdmin.isNotEmpty) body['notas_admin'] = notasAdmin;
    final res = await _api.patch('/denuncias/$id', body: body);
    return Denuncia.fromJson(res as Map<String, dynamic>);
  }
}
