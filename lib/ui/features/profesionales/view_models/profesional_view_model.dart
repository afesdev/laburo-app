import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';

class ProfesionalListViewModel extends ChangeNotifier {
  final ProfesionalRepository _repo;

  ProfesionalListViewModel(this._repo);

  List<Profesional> _items = [];
  bool _loading = false;
  bool _loadingMore = false;
  String? _error;
  int _page = 1;
  int _totalPages = 1;
  String? _q;
  String? _ciudad;
  int? _categoriaId;

  List<Profesional> get items => _items;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;
  bool get hasMore => _page < _totalPages;

  void setFilters({String? q, String? ciudad, int? categoriaId}) {
    _q = q;
    _ciudad = ciudad;
    _categoriaId = categoriaId;
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    _page = 1;
    notifyListeners();

    try {
      final res = await _repo.getAll(page: _page, q: _q, ciudad: _ciudad, categoria: _categoriaId);
      _items = res.data;
      _totalPages = res.totalPages;
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadMore() async {
    if (_loadingMore || !hasMore) return;
    _loadingMore = true;
    notifyListeners();

    try {
      _page++;
      final res = await _repo.getAll(page: _page, q: _q, ciudad: _ciudad, categoria: _categoriaId);
      _items.addAll(res.data);
      _loadingMore = false;
      notifyListeners();
    } catch (_) {
      _page--;
      _loadingMore = false;
      notifyListeners();
    }
  }
}

class ProfesionalDetailViewModel extends ChangeNotifier {
  final ProfesionalRepository _repo;

  ProfesionalDetailViewModel(this._repo);

  Profesional? _profesional;
  bool _loading = true;
  String? _error;

  Profesional? get profesional => _profesional;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _profesional = await _repo.getById(id);
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> removeServicio(int id) async {
    try {
      await _repo.removeServicio(id);
      if (_profesional != null) {
        _profesional!.servicios?.removeWhere((s) => s.id == id);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error removing service: $e');
    }
  }
}
