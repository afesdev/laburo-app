import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/repositories/auth_repository.dart';
import 'package:oficiosapp/data/models/usuario.dart';
import 'package:oficiosapp/data/models/profesional.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepo;

  AuthViewModel(this._authRepo);

  Usuario? _user;
  bool _loading = false;
  String? _error;

  Usuario? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  Profesional? get profesional => _user?.profesional;

  Future<void> checkSession() async {
    final logged = await _authRepo.isLoggedIn();
    if (logged) {
      try {
        final profile = await _authRepo.getProfile();
        _user = Usuario.fromJson(profile);
      } catch (_) {
        await _authRepo.logout();
      }
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _authRepo.login(email, password);
      _user = res.usuario;
      await checkSession();
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String nombre, String email, String password, String telefono, String rol) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _authRepo.register(nombre, email, password, telefono, rol);
      _user = res.usuario;
      await checkSession();
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<String?> forgotPassword(String email) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _authRepo.forgotPassword(email);
      _loading = false;
      notifyListeners();
      return res['mensaje'] as String?;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<String?> resetPassword(String token, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await _authRepo.resetPassword(token, password);
      _loading = false;
      notifyListeners();
      return res['mensaje'] as String?;
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<void> refreshProfile() async {
    try {
      final data = await _authRepo.getProfile();
      _user = Usuario.fromJson(data);
      notifyListeners();
    } catch (_) {}
  }

  Future<bool> toggleVisibilidadUbicacion(int ubicacionId, bool visible) async {
    try {
      await _authRepo.toggleVisibilidadUbicacion(ubicacionId, visible);
      await refreshProfile();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await _authRepo.logout();
    _user = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
