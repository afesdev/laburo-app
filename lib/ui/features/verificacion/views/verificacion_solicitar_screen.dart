import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:oficiosapp/data/repositories/verificacion_repository.dart';
import 'package:oficiosapp/data/services/api_service.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kPrimTint = Color(0xFFF5F3FF);
const _kBg = Color(0xFFF8F9FC);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kBorder = Color(0xFFE4E4E7);
const _kGreen = Color(0xFF10B981);
const _kRed = Color(0xFFEF4444);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

final _tiposDocumento = [
  'Cédula de ciudadanía',
  'Tarjeta de identidad',
  'Cédula de extranjería',
  'Pasaporte',
  'Permiso de protección temporal (PPT)',
];

class VerificacionSolicitarScreen extends StatefulWidget {
  const VerificacionSolicitarScreen({super.key});

  @override
  State<VerificacionSolicitarScreen> createState() =>
      _VerificacionSolicitarScreenState();
}

class _VerificacionSolicitarScreenState
    extends State<VerificacionSolicitarScreen> {
  final _picker = ImagePicker();
  final _formKey = GlobalKey<FormState>();

  String? _tipoDocumento;
  File? _documentoFile;
  File? _documentoTraseroFile;
  File? _selfieFile;
  String? _documentoUrl;
  String? _documentoTraseroUrl;
  String? _selfieUrl;
  bool _sending = false;
  bool _sent = false;
  String? _error;

  Future<void> _pickImage(String slot) async {
    final src = await showDialog<ImageSource>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(slot == 'selfie' ? 'Selfie' : 'Foto del documento'),
        content: const Text('Selecciona una fuente'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: const Text('Cámara'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: const Text('Galería'),
          ),
        ],
      ),
    );
    if (src == null) return;

    final file = await _picker.pickImage(source: src, maxWidth: 1200);
    if (file != null) {
      setState(() {
        if (slot == 'frente') {
          _documentoFile = File(file.path);
          _documentoUrl = null;
        } else if (slot == 'trasero') {
          _documentoTraseroFile = File(file.path);
          _documentoTraseroUrl = null;
        } else {
          _selfieFile = File(file.path);
          _selfieUrl = null;
        }
      });
    }
  }

  Future<String> _uploadFile(File file, String folder) async {
    final api = context.read<ApiService>();
    final res = await api.uploadFile('/uploads/$folder', filePath: file.path);
    return res['url'] as String;
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;
    if (_documentoFile == null) {
      setState(() => _error = 'Debes agregar la foto frontal del documento');
      return;
    }
    if (_documentoTraseroFile == null) {
      setState(() => _error = 'Debes agregar la foto trasera del documento');
      return;
    }
    if (_tipoDocumento == null) {
      setState(() => _error = 'Selecciona el tipo de documento');
      return;
    }

    setState(() {
      _sending = true;
      _error = null;
    });

    try {
      final docUrl = await _uploadFile(_documentoFile!, 'verificaciones');
      final docTraseroUrl = await _uploadFile(_documentoTraseroFile!, 'verificaciones');
      String? selfieUrl;
      if (_selfieFile != null) {
        selfieUrl = await _uploadFile(_selfieFile!, 'verificaciones');
      }
      final repo = context.read<VerificacionRepository>();
      await repo.solicitar(
        tipoDocumento: _tipoDocumento!,
        documentoUrl: docUrl,
        documentoTraseroUrl: docTraseroUrl,
        selfieUrl: selfieUrl,
      );

      await context.read<AuthViewModel>().refreshProfile();

      setState(() {
        _sent = true;
        _sending = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _sending = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sent) {
      return Scaffold(
        backgroundColor: _kBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: _kText),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: _kPrimTint,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(
                    Icons.hourglass_top_rounded,
                    size: 40,
                    color: _kPrimary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Solicitud enviada',
                  style: _ts(22, FontWeight.w700, _kText),
                ),
                const SizedBox(height: 8),
                Text(
                  'Recibirás un correo cuando tu identidad sea verificada.',
                  textAlign: TextAlign.center,
                  style: _ts(
                    14,
                    FontWeight.w400,
                    _kMuted,
                  ).copyWith(height: 1.5),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () => Navigator.pop(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: _kPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Entendido',
                    style: _ts(15, FontWeight.w600, Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _kText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Verificar identidad',
          style: _ts(18, FontWeight.w700, _kText),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Necesitamos la foto frontal y trasera de tu documento oficial, y opcionalmente un selfie.',
                style: _ts(14, FontWeight.w400, _kMuted).copyWith(height: 1.5),
              ),
              const SizedBox(height: 28),

              // Tipo de documento
              Text(
                'Tipo de documento',
                style: _ts(15, FontWeight.w600, _kText),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _tipoDocumento,
                decoration: _inputDec('Selecciona...'),
                items: _tiposDocumento
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) => setState(() => _tipoDocumento = v),
                validator: (v) => v == null ? 'Requerido' : null,
              ),
              const SizedBox(height: 24),

              // Documento — frente y trasero en fila
              Text(
                'Foto del documento',
                style: _ts(15, FontWeight.w600, _kText),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Parte frontal *',
                            style: _ts(12, FontWeight.w500, _kMuted)),
                        const SizedBox(height: 6),
                        _ImagePickerBox(
                          file: _documentoFile,
                          label: 'Frente',
                          onTap: () => _pickImage('frente'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Parte trasera *',
                            style: _ts(12, FontWeight.w500, _kMuted)),
                        const SizedBox(height: 6),
                        _ImagePickerBox(
                          file: _documentoTraseroFile,
                          label: 'Trasera',
                          onTap: () => _pickImage('trasero'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Selfie
              Row(
                children: [
                  Text(
                    'Selfie (opcional)',
                    style: _ts(15, FontWeight.w600, _kText),
                  ),
                  const SizedBox(width: 6),
                  Icon(Icons.info_outline, size: 16, color: _kMuted),
                ],
              ),
              const SizedBox(height: 8),
              _ImagePickerBox(
                file: _selfieFile,
                label: 'Toca para tomar o seleccionar selfie',
                onTap: () => _pickImage('selfie'),
              ),
              const SizedBox(height: 32),

              if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: _kRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_error!, style: _ts(13, FontWeight.w500, _kRed)),
                ),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _sending ? null : _enviar,
                  style: FilledButton.styleFrom(
                    backgroundColor: _kPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _sending
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Enviar solicitud',
                          style: _ts(15, FontWeight.w600, Colors.white),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDec(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _kBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(color: _kBorder),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );
}

class _ImagePickerBox extends StatelessWidget {
  final File? file;
  final String label;
  final VoidCallback onTap;

  const _ImagePickerBox({
    required this.file,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _kBorder),
        ),
        child: file != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(file!, fit: BoxFit.cover),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onTap,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.5),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_rounded,
                    size: 36,
                    color: _kMuted.withValues(alpha: 0.6),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: _ts(13, FontWeight.w400, _kMuted),
                  ),
                ],
              ),
      ),
    );
  }
}
