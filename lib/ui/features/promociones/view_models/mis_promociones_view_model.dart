import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/data/repositories/promocion_repository.dart';

class MisPromocionesViewModel extends ChangeNotifier {
  final PromocionRepository _repo;

  MisPromocionesViewModel(this._repo);

  List<Promocion> _items = [];
  bool _loading = false;
  String? _error;
  String? _successMsg;

  List<Promocion> get items => _items;
  bool get loading => _loading;
  String? get error => _error;
  String? get successMsg => _successMsg;

  void clearMessages() {
    _error = null;
    _successMsg = null;
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      _items = await _repo.getMisPromociones();
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> cancelar(int promocionId) async {
    try {
      await _repo.cancelar(promocionId);
      _successMsg = 'Promoción cancelada correctamente.';
      await load();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> registrarPago({
    required int promocionId,
    required int monto,
    required String metodoPago,
    required String referencia,
    String? notas,
  }) async {
    try {
      await _repo.registrarPago(promocionId, {
        'monto': monto,
        'metodo_pago': metodoPago,
        'referencia_externa': referencia,
        if (notas != null && notas.isNotEmpty) 'notas': notas,
      });
      _successMsg = '¡Pago registrado! Tu promoción está en revisión.';
      await load();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<Promocion?> crearPromocion(Map<String, dynamic> data) async {
    try {
      final promo = await _repo.crear(data);
      await load();
      return promo;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }
}
