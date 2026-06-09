import 'package:flutter/material.dart';
import 'package:oficiosapp/data/models/servicio.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

const _c0 = Color(0xFF4F6EF7);
const _cBg = Color(0xFFF4F6FB);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);

TextStyle _t(double sz, FontWeight w, Color c, {double? h}) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c, height: h);

class AddServicioScreen extends StatefulWidget {
  final int profesionalId;
  final Servicio? servicio;

  const AddServicioScreen({
    super.key,
    required this.profesionalId,
    this.servicio,
  });

  @override
  State<AddServicioScreen> createState() => _AddServicioScreenState();
}

class _AddServicioScreenState extends State<AddServicioScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _minPriceCtrl = TextEditingController();
  final _maxPriceCtrl = TextEditingController();
  final _duracionHorasCtrl = TextEditingController();
  final _duracionMinCtrl = TextEditingController();
  final _precioDescCtrl = TextEditingController();

  bool _saving = false;
  bool get _isEditing => widget.servicio != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final s = widget.servicio!;
      _nombreCtrl.text = s.nombre;
      _descCtrl.text = s.descripcion ?? '';
      if (s.duracionEstimadaMin != null) {
        _duracionHorasCtrl.text = (s.duracionEstimadaMin! ~/ 60).toString();
        _duracionMinCtrl.text = (s.duracionEstimadaMin! % 60).toString();
      }
      if (s.precios.isNotEmpty) {
        final p = s.precios.first;
        _minPriceCtrl.text = p.precioMin.toString();
        if (p.precioMax != null) _maxPriceCtrl.text = p.precioMax.toString();
        _precioDescCtrl.text = p.descripcionPrecio ?? '';
      }
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descCtrl.dispose();
    _minPriceCtrl.dispose();
    _maxPriceCtrl.dispose();
    _duracionHorasCtrl.dispose();
    _duracionMinCtrl.dispose();
    _precioDescCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final repo = context.read<ProfesionalRepository>();

      final Map<String, dynamic> data = {
        'nombre': _nombreCtrl.text.trim(),
        'descripcion': _descCtrl.text.trim(),
        'duracion_estimada_min': (int.tryParse(_duracionHorasCtrl.text) ?? 0) * 60 + (int.tryParse(_duracionMinCtrl.text) ?? 0),
        'precios': [
          {
            'precio_min': double.parse(_minPriceCtrl.text),
            'precio_max': _maxPriceCtrl.text.isNotEmpty ? double.parse(_maxPriceCtrl.text) : null,
            'moneda': 'COP',
            if (_precioDescCtrl.text.trim().isNotEmpty)
              'descripcion_precio': _precioDescCtrl.text.trim(),
          }
        ]
      };

      if (_isEditing) {
        await repo.updateServicio(widget.servicio!.id, data);
      } else {
        await repo.addServicio(widget.profesionalId, data);
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditing ? 'Editar Servicio' : 'Nuevo Servicio';

    return Scaffold(
      backgroundColor: _cBg,
      appBar: AppBar(
        backgroundColor: _cBg,
        elevation: 0,
        title: Text(title, style: _t(18, FontWeight.w800, _cText)),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: _cText),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            _buildField(
              label: 'Nombre del servicio',
              hint: 'Ej: Instalación de grifería',
              controller: _nombreCtrl,
              validator: (v) => v?.isEmpty == true ? 'Requerido' : null,
            ),
            const SizedBox(height: 20),
            _buildField(
              label: 'Descripción (opcional)',
              hint: 'Detalla qué incluye el servicio...',
              controller: _descCtrl,
              maxLines: 3,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    label: 'Precio Mínimo',
                    hint: '0.00',
                    controller: _minPriceCtrl,
                    keyboardType: TextInputType.number,
                    validator: (v) => v?.isEmpty == true ? 'Requerido' : null,
                    prefix: const Text('\$ ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildField(
                    label: 'Precio Máximo',
                    hint: 'Opcional',
                    controller: _maxPriceCtrl,
                    keyboardType: TextInputType.number,
                    prefix: const Text('\$ ', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildField(
              label: 'Descripción del precio (opcional)',
              hint: 'Ej: Mano de obra únicamente, Material incluido...',
              controller: _precioDescCtrl,
              maxLines: 2,
            ),
            const SizedBox(height: 20),
            Text('Duración estimada', style: _t(14, FontWeight.w700, _cText)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildField(
                    label: 'Horas',
                    hint: '0',
                    controller: _duracionHorasCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: _buildField(
                    label: 'Minutos',
                    hint: '30',
                    controller: _duracionMinCtrl,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _c0,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: _saving
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text(_isEditing ? 'ACTUALIZAR SERVICIO' : 'GUARDAR SERVICIO', style: _t(15, FontWeight.w800, Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType? keyboardType,
    Widget? prefix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: _t(14, FontWeight.w700, _cText)),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: _t(15, FontWeight.w500, _cText),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: _t(15, FontWeight.w400, _cSub.withOpacity(0.5)),
            filled: true,
            fillColor: _cSurf,
            prefix: prefix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _cBord),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: _c0, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Colors.redAccent),
            ),
          ),
        ),
      ],
    );
  }
}
