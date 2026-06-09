import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/data/models/resena.dart';

class ResenaRepository {
  final ApiService _api;

  ResenaRepository(this._api);

  Future<List<Resena>> getByPublicacion(int publicacionId) async {
    final res = await _api.get(
      '/publicaciones/$publicacionId/resenas',
      auth: false,
    );
    final items = res['data'] is List
        ? res['data'] as List
        : res['resenas'] is List
            ? res['resenas'] as List
            : <dynamic>[];
    return items
        .map((e) => Resena.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Resena> create({
    required int publicacionId,
    required int puntuacion,
    String? comentario,
  }) async {
    final res = await _api.post(
      '/publicaciones/$publicacionId/resenas',
      body: {
        'puntuacion': puntuacion,
        if (comentario != null && comentario.isNotEmpty) 'comentario': comentario,
      },
      auth: true,
    );
    return Resena.fromJson(res);
  }
}
