import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/repositories/like_repository.dart';

/// Gestiona el estado de likes de publicaciones.
///
/// - [_likedIds]   : Set de IDs de publicaciones a las que el usuario dio like.
///                   Se precarga al login con un solo request.
/// - [_counts]     : Mapa publicacion_id → total de likes (optimista).
///
/// Los contadores base vienen del feed (pub.likesCount).
/// Al hacer toggle se actualiza optimistamente y luego se confirma con la API.
class LikeViewModel extends ChangeNotifier {
  final LikeRepository _repo;

  LikeViewModel(this._repo);

  final Set<int> _likedIds = {};
  final Map<int, int> _counts = {};
  bool _loaded = false;

  bool isLiked(int publicacionId) => _likedIds.contains(publicacionId);

  /// Retorna el count sobreescrito si hay uno local, o el valor del feed.
  int getCount(int publicacionId, int feedCount) =>
      _counts.containsKey(publicacionId) ? _counts[publicacionId]! : feedCount;

  bool get loaded => _loaded;

  /// Siembra el estado de un like desde el feed (antes de que el servidor responda).
  /// No hace nada si ya se cargó el estado real desde el servidor.
  /// Llamar de forma sincrónica justo antes de un toggle para que el ViewModel
  /// conozca el estado actual y no invierta el like por error.
  void seedFromFeed(int publicacionId, bool liked) {
    if (_loaded) return; // ya hay datos del servidor → no pisar
    if (liked) {
      _likedIds.add(publicacionId);
    } else {
      _likedIds.remove(publicacionId);
    }
    // No se notifica — la UI ya muestra el estado correcto vía feedLiked.
  }

  /// Carga los IDs de publicaciones que le gustan al usuario.
  /// Llamar una vez al iniciar sesión.
  Future<void> loadMisLikes() async {
    if (_loaded) return;
    try {
      final ids = await _repo.getMisLikes();
      _likedIds
        ..clear()
        ..addAll(ids);
      _loaded = true;
      notifyListeners();
    } catch (_) {
      // Silencioso — el usuario simplemente verá los corazones sin estado inicial
    }
  }

  /// Alterna like optimistamente y confirma con la API.
  Future<void> toggle(int publicacionId, int currentCount) async {
    final wasLiked = _likedIds.contains(publicacionId);

    // Actualización optimista
    if (wasLiked) {
      _likedIds.remove(publicacionId);
      _counts[publicacionId] = (currentCount - 1).clamp(0, 999999);
    } else {
      _likedIds.add(publicacionId);
      _counts[publicacionId] = currentCount + 1;
    }
    notifyListeners();

    try {
      final result = await _repo.toggle(publicacionId);
      // Confirmar con el valor real del servidor
      _counts[publicacionId] = result.totalLikes;
      if (result.liked) {
        _likedIds.add(publicacionId);
      } else {
        _likedIds.remove(publicacionId);
      }
      notifyListeners();
    } catch (_) {
      // Revertir si falla
      if (wasLiked) {
        _likedIds.add(publicacionId);
      } else {
        _likedIds.remove(publicacionId);
      }
      _counts[publicacionId] = currentCount;
      notifyListeners();
    }
  }

  /// Limpiar al cerrar sesión.
  void clear() {
    _likedIds.clear();
    _counts.clear();
    _loaded = false;
    notifyListeners();
  }
}
