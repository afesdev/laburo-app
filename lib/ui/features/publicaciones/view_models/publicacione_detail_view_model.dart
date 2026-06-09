import 'package:flutter/foundation.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/models/resena.dart';
import 'package:oficiosapp/data/repositories/publicacione_repository.dart';
import 'package:oficiosapp/data/repositories/resena_repository.dart';
import 'package:oficiosapp/data/repositories/denuncia_repository.dart';

class PublicacioneDetailViewModel extends ChangeNotifier {
  final PublicacioneRepository _repo;
  final ResenaRepository _resenaRepo;
  final DenunciaRepository _denunciaRepo;

  PublicacioneDetailViewModel(
    this._repo,
    this._resenaRepo,
    this._denunciaRepo,
  );

  Publicacione? _publicacione;
  bool _loading = true;
  String? _error;

  List<Resena> _resenas = [];
  bool _loadingResenas = false;
  String? _resenaError;

  bool _submittingResena = false;
  bool _submittingDenuncia = false;
  String? _submitError;
  bool _resenaEnviada = false;
  bool _denunciaEnviada = false;

  Publicacione? get publicacione => _publicacione;
  bool get loading => _loading;
  String? get error => _error;

  List<Resena> get resenas => _resenas;
  bool get loadingResenas => _loadingResenas;
  String? get resenaError => _resenaError;

  bool get submittingResena => _submittingResena;
  bool get submittingDenuncia => _submittingDenuncia;
  String? get submitError => _submitError;
  bool get resenaEnviada => _resenaEnviada;
  bool get denunciaEnviada => _denunciaEnviada;

  double get promedioResenas {
    if (_resenas.isEmpty) return 0;
    return _resenas.map((r) => r.puntuacion).reduce((a, b) => a + b) /
        _resenas.length;
  }

  Future<void> load(int id) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _publicacione = await _repo.getById(id);
      _loading = false;
      notifyListeners();
      await loadResenas(id);
    } catch (e) {
      _loading = false;
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadResenas(int publicacionId) async {
    _loadingResenas = true;
    _resenaError = null;
    notifyListeners();
    try {
      _resenas = await _resenaRepo.getByPublicacion(publicacionId);
    } catch (e) {
      _resenaError = e.toString();
    } finally {
      _loadingResenas = false;
      notifyListeners();
    }
  }

  Future<bool> enviarResena({
    required int publicacionId,
    required int puntuacion,
    String? comentario,
  }) async {
    _submittingResena = true;
    _submitError = null;
    _resenaEnviada = false;
    notifyListeners();
    try {
      final nueva = await _resenaRepo.create(
        publicacionId: publicacionId,
        puntuacion: puntuacion,
        comentario: comentario,
      );
      _resenas = [nueva, ..._resenas];
      _resenaEnviada = true;
      return true;
    } catch (e) {
      _submitError = e.toString();
      return false;
    } finally {
      _submittingResena = false;
      notifyListeners();
    }
  }

  Future<void> remove() async {
    if (_publicacione == null) return;
    try {
      await _repo.delete(_publicacione!.id);
      _publicacione = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> enviarDenuncia({
    required String tipo,
    required int referenciaId,
    required String motivo,
    String? descripcion,
  }) async {
    _submittingDenuncia = true;
    _submitError = null;
    _denunciaEnviada = false;
    notifyListeners();
    try {
      await _denunciaRepo.reportar(
        tipo: tipo,
        referenciaId: referenciaId,
        motivo: motivo,
        descripcion: descripcion,
      );
      _denunciaEnviada = true;
      return true;
    } catch (e) {
      _submitError = e.toString();
      return false;
    } finally {
      _submittingDenuncia = false;
      notifyListeners();
    }
  }
}
