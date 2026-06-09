import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/repositories/favorito_repository.dart';

class FavoritoViewModel extends ChangeNotifier {
  final FavoritoRepository _repo;

  FavoritoViewModel(this._repo);

  List<Profesional> _items = [];
  // Optimistic set de IDs para isSaved() inmediato sin depender de _items completo
  final Set<int> _savedIds = {};
  bool _loading = true;
  String? _error;

  List<Profesional> get items => _items;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load(int clienteId) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _repo.getByCliente(clienteId);
      _items = res.data;
      _savedIds
        ..clear()
        ..addAll(_items.map((p) => p.id));
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  bool isSaved(int profesionalId) => _savedIds.contains(profesionalId);

  Future<void> toggle(int clienteId, int profesionalId) async {
    if (_savedIds.contains(profesionalId)) {
      _savedIds.remove(profesionalId);
      _items.removeWhere((p) => p.id == profesionalId);
      notifyListeners();
      await _repo.remove(clienteId, profesionalId);
    } else {
      _savedIds.add(profesionalId);
      notifyListeners();
      await _repo.add(clienteId, profesionalId);
    }
  }
}
