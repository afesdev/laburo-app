import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/models/categoria.dart';
import 'package:oficiosapp/data/repositories/categoria_repository.dart';

class HomeViewModel extends ChangeNotifier {
  final CategoriaRepository _catRepo;

  HomeViewModel(this._catRepo);

  List<Categoria> _categorias = [];
  bool _loading = true;
  String? _error;

  List<Categoria> get categorias => _categorias;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _categorias = await _catRepo.getAll();
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
    }
  }
}
