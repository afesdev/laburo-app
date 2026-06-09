import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/data/models/verificacione.dart';

class VerificacionRepository {
  final ApiService _api;

  VerificacionRepository(this._api);

  Future<Verificacione> solicitar({
    required String tipoDocumento,
    required String documentoUrl,
    String? documentoTraseroUrl,
    String? selfieUrl,
  }) async {
    final body = <String, dynamic>{
      'tipo_documento': tipoDocumento,
      'documento_url': documentoUrl,
    };
    if (documentoTraseroUrl != null) body['documento_trasero_url'] = documentoTraseroUrl;
    if (selfieUrl != null) body['selfie_url'] = selfieUrl;
    final res = await _api.post('/verificaciones/solicitar', body: body);
    return Verificacione.fromJson(res);
  }

  Future<Verificacione?> miVerificacion() async {
    final res = await _api.get('/verificaciones/mi-verificacion');
    if (res == null) return null;
    return Verificacione.fromJson(res as Map<String, dynamic>);
  }

  Future<List<Verificacione>> pendientes() async {
    final res = await _api.get('/verificaciones/pendientes');
    final list = res as List<dynamic>;
    return list
        .map((e) => Verificacione.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Verificacione>> todas() async {
    final res = await _api.get('/verificaciones');
    final list = res as List<dynamic>;
    return list
        .map((e) => Verificacione.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Verificacione> revisar({
    required int id,
    required String estado,
    String? notasAdmin,
  }) async {
    final body = <String, dynamic>{'estado': estado};
    if (notasAdmin != null) body['notas_admin'] = notasAdmin;
    final res = await _api.patch('/verificaciones/$id/revisar', body: body);
    return Verificacione.fromJson(res);
  }
}
