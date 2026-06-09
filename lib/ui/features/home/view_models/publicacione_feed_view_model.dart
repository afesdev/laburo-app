import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/repositories/publicacione_repository.dart';

class PublicacioneFeedViewModel extends ChangeNotifier {
  final PublicacioneRepository _repo;

  PublicacioneFeedViewModel(this._repo);

  List<Publicacione> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;
  String? _currentQ;

  List<Publicacione> get items => _items;
  bool get loading => _loading;
  bool get loadingMore => _loadingMore;
  String? get error => _error;

  Future<void> load({int? categoriaId, String? q}) async {
    _currentQ = q;
    _loading = true;
    _page = 1;
    _hasMore = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getAll(page: _page, limit: 10, categoriaId: categoriaId, q: q);
      _items = res.data;
      _hasMore = res.hasMore;
      _page++;
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadMore({int? categoriaId}) async {
    if (_loadingMore || !_hasMore) return;
    _loadingMore = true;
    notifyListeners();

    try {
      final res = await _repo.getAll(page: _page, limit: 10, categoriaId: categoriaId, q: _currentQ);
      _items.addAll(res.data);
      _hasMore = res.hasMore;
      _page++;
      _loadingMore = false;
      notifyListeners();
    } catch (e) {
      _loadingMore = false;
      notifyListeners();
    }
  }
}
