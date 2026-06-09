import 'package:oficiosapp/data/services/api_service.dart';

class LikeStatus {
  final bool liked;
  final int totalLikes;

  const LikeStatus({required this.liked, required this.totalLikes});

  factory LikeStatus.fromJson(Map<String, dynamic> json) => LikeStatus(
        liked: json['liked'] as bool,
        totalLikes: json['total_likes'] as int,
      );
}

class LikeRepository {
  final ApiService _api;
  LikeRepository(this._api);

  /// Alterna like/unlike. Devuelve el estado resultante.
  Future<LikeStatus> toggle(int publicacionId) async {
    final res = await _api.post(
      '/likes-publicaciones/toggle',
      body: {'publicacion_id': publicacionId},
    );
    return LikeStatus.fromJson(res);
  }

  /// Lista de IDs de publicaciones que le gustan al usuario autenticado.
  Future<List<int>> getMisLikes() async {
    final res = await _api.get('/likes-publicaciones/mis-likes');
    return (res as List).map((e) => e as int).toList();
  }
}
