import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

const _c0 = Color(0xFF4F6EF7);
const _c2 = Color(0xFFEEF2FF);
const _cBg = Color(0xFFF4F6FB);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);
const _cGreen = Color(0xFF10B981);

TextStyle _t(double sz, FontWeight w, Color c, {double? h, double? ls}) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c, height: h, letterSpacing: ls);

class UbicacionFormResult {
  final String direccion;
  final String ciudad;
  final String? estado;
  final String pais;
  final double? latitud;
  final double? longitud;
  final bool esPrincipal;
  final bool visibleEnMapa;

  UbicacionFormResult({
    required this.direccion,
    required this.ciudad,
    this.estado,
    this.pais = 'Colombia',
    this.latitud,
    this.longitud,
    this.esPrincipal = false,
    this.visibleEnMapa = true,
  });
}

class UbicacionFormScreen extends StatefulWidget {
  final UbicacionFormResult? initial;
  const UbicacionFormScreen({super.key, this.initial});

  @override
  State<UbicacionFormScreen> createState() => _UbicacionFormScreenState();
}

class _UbicacionFormScreenState extends State<UbicacionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _dirCtrl;
  late TextEditingController _ciudadCtrl;
  late TextEditingController _estadoCtrl;
  late TextEditingController _paisCtrl;
  late TextEditingController _latCtrl;
  late TextEditingController _lngCtrl;
  bool _esPrincipal = false;
  bool _visibleEnMapa = true;
  bool _gpsLoading = false;

  @override
  void initState() {
    super.initState();
    _dirCtrl = TextEditingController(text: widget.initial?.direccion ?? '');
    _ciudadCtrl = TextEditingController(text: widget.initial?.ciudad ?? '');
    _estadoCtrl = TextEditingController(text: widget.initial?.estado ?? '');
    _paisCtrl = TextEditingController(text: widget.initial?.pais ?? 'Colombia');
    _latCtrl = TextEditingController(text: widget.initial?.latitud?.toStringAsFixed(6) ?? '');
    _lngCtrl = TextEditingController(text: widget.initial?.longitud?.toStringAsFixed(6) ?? '');
    _esPrincipal = widget.initial?.esPrincipal ?? false;
    _visibleEnMapa = widget.initial?.visibleEnMapa ?? true;
  }

  @override
  void dispose() {
    _dirCtrl.dispose();
    _ciudadCtrl.dispose();
    _estadoCtrl.dispose();
    _paisCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  Future<void> _gpsFill() async {
    final perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      final req = await Geolocator.requestPermission();
      if (req == LocationPermission.denied) return;
    }
    setState(() => _gpsLoading = true);
    try {
      final pos = await Geolocator.getCurrentPosition();
      _latCtrl.text = pos.latitude.toStringAsFixed(6);
      _lngCtrl.text = pos.longitude.toStringAsFixed(6);
      final marks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (marks.isNotEmpty) {
        final m = marks.first;
        _dirCtrl.text = '${m.street ?? ''} ${m.subLocality ?? ''}'.trim();
        _ciudadCtrl.text = m.locality ?? _ciudadCtrl.text;
        _estadoCtrl.text = m.administrativeArea ?? _estadoCtrl.text;
        _paisCtrl.text = m.country ?? _paisCtrl.text;
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error al obtener ubicación'), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) setState(() => _gpsLoading = false);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      UbicacionFormResult(
        direccion: _dirCtrl.text.trim(),
        ciudad: _ciudadCtrl.text.trim(),
        estado: _estadoCtrl.text.trim().isEmpty ? null : _estadoCtrl.text.trim(),
        pais: _paisCtrl.text.trim().isEmpty ? 'Colombia' : _paisCtrl.text.trim(),
        latitud: double.tryParse(_latCtrl.text),
        longitud: double.tryParse(_lngCtrl.text),
        esPrincipal: _esPrincipal,
        visibleEnMapa: _visibleEnMapa,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cBg,
      appBar: AppBar(
        backgroundColor: _cSurf,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          widget.initial != null ? 'Editar ubicación' : 'Agregar ubicación',
          style: _t(18, FontWeight.w800, _cText, ls: -0.5),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: _cText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _save,
            child: Text('Guardar', style: _t(15, FontWeight.w700, _c0)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _gpsLoading ? null : _gpsFill,
                icon: _gpsLoading
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.my_location_rounded, size: 18),
                label: Text(_gpsLoading ? 'Obteniendo...' : 'Usar mi ubicación actual'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _c0,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
            const SizedBox(height: 28),
            _buildField(label: 'Dirección', icon: Icons.location_on_outlined, controller: _dirCtrl, validator: (v) => v!.trim().isEmpty ? 'Requerido' : null),
            const SizedBox(height: 20),
            _buildField(label: 'Ciudad', icon: Icons.location_city_outlined, controller: _ciudadCtrl, validator: (v) => v!.trim().isEmpty ? 'Requerido' : null),
            const SizedBox(height: 20),
            _buildField(label: 'Estado / Departamento', icon: Icons.map_outlined, controller: _estadoCtrl),
            const SizedBox(height: 20),
            _buildField(label: 'País', icon: Icons.public_outlined, controller: _paisCtrl),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildField(label: 'Latitud', icon: Icons.pin_drop_outlined, controller: _latCtrl, keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: _buildField(label: 'Longitud', icon: Icons.pin_drop_outlined, controller: _lngCtrl, keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              value: _esPrincipal,
              onChanged: (v) => setState(() => _esPrincipal = v ?? false),
              title: Text('Marcar como ubicación principal', style: _t(14, FontWeight.w600, _cText)),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              activeColor: _c0,
            ),
            const SizedBox(height: 8),

            // Toggle visibilidad en mapa
            GestureDetector(
              onTap: () => setState(() => _visibleEnMapa = !_visibleEnMapa),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _visibleEnMapa ? const Color(0xFFECFDF5) : const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _visibleEnMapa ? const Color(0xFF6EE7B7) : _cBord,
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 44,
                      height: 26,
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: _visibleEnMapa ? _cGreen : const Color(0xFFD1D5DB),
                      ),
                      child: AnimatedAlign(
                        duration: const Duration(milliseconds: 200),
                        alignment: _visibleEnMapa ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _visibleEnMapa ? 'Visible en el mapa' : 'Oculto en el mapa',
                          style: _t(14, FontWeight.w700, _visibleEnMapa ? const Color(0xFF065F46) : _cSub),
                        ),
                        Text(
                          _visibleEnMapa
                              ? 'Los clientes pueden encontrarte'
                              : 'No apareces en búsquedas por mapa',
                          style: _t(12, FontWeight.w500, _cSub),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Icon(
                      _visibleEnMapa ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      color: _visibleEnMapa ? _cGreen : _cSub,
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: _t(11, FontWeight.w700, _cSub, ls: 0.5)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: _cSurf,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: _cBord),
          ),
          child: TextFormField(
            controller: controller,
            keyboardType: keyboardType,
            style: _t(15, FontWeight.w600, _cText),
            decoration: InputDecoration(
              prefixIcon: Container(
                margin: const EdgeInsets.only(right: 12),
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: _c2, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, color: _c0, size: 18),
              ),
              prefixIconConstraints: const BoxConstraints(minWidth: 40),
              isDense: true,
              border: InputBorder.none,
              errorStyle: _t(12, FontWeight.w500, Colors.redAccent),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
