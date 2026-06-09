import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/data/services/api_service.dart';

class PromocionRepository {
  final ApiService _api;
  const PromocionRepository(this._api);

  /// Promociones activas para el feed del Home.
  Future<List<Promocion>> getActivas() async {
    final res = await _api.get('/promociones/activas');
    return (res as List)
        .map((e) => Promocion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Planes disponibles con precios en COP.
  Future<List<PlanPromocion>> getPlanes() async {
    final res = await _api.get('/promociones/planes');
    return (res as List)
        .map((e) => PlanPromocion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Mis promociones (panel del profesional).
  Future<List<Promocion>> getMisPromociones() async {
    final res = await _api.get('/promociones/mis-promociones');
    return (res as List)
        .map((e) => Promocion.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Crea una nueva promoción.
  Future<Promocion> crear(Map<String, dynamic> data) async {
    final res = await _api.post('/promociones', body: data);
    return Promocion.fromJson(res);
  }

  /// Registra el pago de una promoción.
  Future<void> registrarPago(int promocionId, Map<String, dynamic> data) async {
    await _api.post('/promociones/$promocionId/pagar', body: data);
  }

  /// Cancela una promoción propia.
  Future<void> cancelar(int promocionId) async {
    await _api.patch('/promociones/$promocionId/cancelar', body: {});
  }

  /// Registra un clic en una promoción (para estadísticas).
  Future<void> registrarClic(int promocionId) async {
    await _api.patch('/promociones/$promocionId/clic', body: {});
  }

  /// Sube una imagen de banner a Firebase a través del backend.
  Future<String> subirImagenBanner(String filePath) async {
    final res = await _api.uploadFile('/uploads/banners', filePath: filePath);
    return res['url'] as String;
  }

  // ── Admin ──────────────────────────────────────────────────────────────────

  Future<List<Promocion>> getAll({String? estado}) async {
    final query = estado != null ? '?estado=$estado' : '';
    final res = await _api.get('/promociones$query');
    return (res as List).map((e) => Promocion.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> aprobar(int id) async {
    await _api.patch('/promociones/$id/aprobar', body: {});
  }

  Future<void> rechazar(int id, String motivo) async {
    await _api.patch('/promociones/$id/rechazar', body: {'motivo': motivo});
  }

  Future<void> expirarVencidas() async {
    await _api.patch('/promociones/admin/expirar-vencidas', body: {});
  }
}
