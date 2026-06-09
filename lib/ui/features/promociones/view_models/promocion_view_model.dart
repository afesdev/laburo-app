import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/data/repositories/promocion_repository.dart';

class PromocionViewModel extends ChangeNotifier {
  final PromocionRepository _repo;

  PromocionViewModel(this._repo);

  List<Promocion> _all = [];
  bool _loading = false;
  bool _loaded = false;
  String? _error;

  bool get loading => _loading;
  bool get loaded => _loaded;
  String? get error => _error;

  /// Banners (tipo='banner') — van en el carrusel arriba
  List<Promocion> get banners =>
      _all.where((p) => p.esBanner && p.banner != null).toList();

  /// Perfiles y publicaciones patrocinadas — se mezclan en el feed
  List<Promocion> get feedItems =>
      _all.where((p) => p.esPerfil || p.esPublicacion).toList();

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _all = await _repo.getActivas();
      _loaded = true;
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> registrarClic(int promocionId) async {
    try {
      await _repo.registrarClic(promocionId);
    } catch (_) {
      // Silencioso — no afectar la UX si falla el tracking
    }
  }
}
