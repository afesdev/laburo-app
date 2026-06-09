import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/repositories/publicacione_repository.dart';

const _c0 = Color(0xFF4F6EF7);
const _c2 = Color(0xFFEEF2FF);
const _cBg = Color(0xFFF8FAFF);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);

TextStyle _t(double sz, FontWeight w, Color c, {double? h}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      height: h,
    );

class CreatePublicationScreen extends StatefulWidget {
  final int profesionalId;
  final Publicacione? publicacion;

  const CreatePublicationScreen({
    super.key,
    required this.profesionalId,
    this.publicacion,
  });

  @override
  State<CreatePublicationScreen> createState() =>
      _CreatePublicationScreenState();
}

class _CreatePublicationScreenState extends State<CreatePublicationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _descripcionCtrl = TextEditingController();
  final _picker = ImagePicker();

  bool _saving = false;
  final List<String> _photoPaths = [];
  bool _uploadingPhotos = false;
  int _uploadProgress = 0;

  bool get _isEditing => widget.publicacion != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final p = widget.publicacion!;
      _tituloCtrl.text = p.titulo;
      _descripcionCtrl.text = p.descripcion ?? '';
    }
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhotos() async {
    final files = await _picker.pickMultiImage(imageQuality: 85);
    if (files.isEmpty) return;
    setState(() {
      _photoPaths.addAll(files.map((f) => f.path));
    });
  }

  void _removePhoto(int index) {
    setState(() => _photoPaths.removeAt(index));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEditing && _photoPaths.isEmpty) {
      _showSnack('Selecciona al menos una foto del trabajo', Colors.orange);
      return;
    }

    setState(() => _saving = true);

    try {
      final repo = context.read<PublicacioneRepository>();

      String? imagenUrl;
      List<String>? fotosUrls;

      if (_photoPaths.isNotEmpty) {
        setState(() => _uploadingPhotos = true);
        final urls = <String>[];
        for (int i = 0; i < _photoPaths.length; i++) {
          setState(() => _uploadProgress = i + 1);
          final url = await repo.uploadPhoto(_photoPaths[i]);
          urls.add(url);
        }
        setState(() => _uploadingPhotos = false);
        imagenUrl = urls.first;
        fotosUrls = urls;
      }

      final data = <String, dynamic>{
        'titulo': _tituloCtrl.text.trim(),
        'descripcion': _descripcionCtrl.text.trim().isNotEmpty
            ? _descripcionCtrl.text.trim()
            : null,
        'imagen_url': ?imagenUrl,
        'fotos_urls': ?fotosUrls,
      };

      if (_isEditing) {
        await repo.update(widget.publicacion!.id, data);
        if (mounted) {
          _showSnack('¡Publicación actualizada con éxito!', Colors.green);
          Navigator.pop(context, true);
        }
      } else {
        data['profesional_id'] = widget.profesionalId;
        await repo.create(data);
        if (mounted) {
          _showSnack('¡Publicación creada con éxito!', Colors.green);
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnack('Error: $e', Colors.red);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showSnack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: _t(14, FontWeight.w600, Colors.white)),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(20),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = _isEditing ? 'Editar Publicación' : 'Nueva Publicación';
    final existingPhotos = _isEditing
        ? [
            if (widget.publicacion!.imagenUrl != null)
              widget.publicacion!.imagenUrl!,
            ...?widget.publicacion?.fotos,
          ]
        : <String>[];

    return Scaffold(
      backgroundColor: _cBg,
      appBar: AppBar(
        backgroundColor: _cBg,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _cText,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(title, style: _t(18, FontWeight.w800, _cText)),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                _buildInputLabel('Título de la publicación'),
                const SizedBox(height: 10),
                _buildTextField(
                  controller: _tituloCtrl,
                  hint: 'Ej: Instalación de tuberías en cocina',
                  icon: Icons.edit_note_rounded,
                  maxLength: 150,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'El título es obligatorio'
                      : null,
                ),
                const SizedBox(height: 24),
                _buildInputLabel('Descripción (opcional)'),
                const SizedBox(height: 10),
                _buildFieldLarge(
                  controller: _descripcionCtrl,
                  hint: 'Cuéntale a tus clientes sobre este trabajo...',
                ),
                const SizedBox(height: 32),
                if (_isEditing && existingPhotos.isNotEmpty) ...[
                  _buildInputLabel('Fotos actuales (${existingPhotos.length})'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: existingPhotos.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (ctx, i) => Container(
                        width: 120,
                        height: 140,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: _cBord),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: CachedNetworkImage(
                          imageUrl: existingPhotos[i],
                          fit: BoxFit.cover,
                          width: 120,
                          height: 140,
                          placeholder: (_, _) => Container(
                            color: _c2,
                            child: const Center(
                              child: Icon(
                                Icons.image_outlined,
                                color: _c0,
                                size: 24,
                              ),
                            ),
                          ),
                          errorWidget: (_, _, _) => Container(
                            color: _c2,
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: _cSub,
                                size: 24,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Divider(color: _cBord, height: 1),
                  const SizedBox(height: 16),
                  Text(
                    'Añadir nuevas fotos',
                    style: _t(13, FontWeight.w700, _cText),
                  ),
                  const SizedBox(height: 8),
                ],
                _buildPhotoSection(),
                const SizedBox(height: 120),
              ],
            ),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _c0.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'Muestra tu trabajo',
            style: _t(12, FontWeight.w700, _c0),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _isEditing ? 'Edita tu publicación' : 'Crea una publicación',
          style: _t(28, FontWeight.w800, _cText, h: 1.1),
        ),
        const SizedBox(height: 8),
        Text(
          _isEditing
              ? 'Actualiza la información de tu trabajo.'
              : 'Sube fotos y describe tus proyectos recientes para atraer más clientes.',
          style: _t(15, FontWeight.w400, _cSub, h: 1.5),
        ),
      ],
    );
  }

  Widget _buildInputLabel(String label) {
    return Text(label, style: _t(15, FontWeight.w700, _cText));
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      maxLength: maxLength,
      validator: validator,
      style: _t(15, FontWeight.w500, _cText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: _t(15, FontWeight.w400, _cSub.withOpacity(0.5)),
        prefixIcon: Icon(icon, color: _c0, size: 22),
        filled: true,
        fillColor: _cSurf,
        counterText: "",
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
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
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
    );
  }

  Widget _buildFieldLarge({
    required TextEditingController controller,
    required String hint,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: 6,
      style: _t(15, FontWeight.w500, _cText),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: _t(15, FontWeight.w400, _cSub.withOpacity(0.5)),
        filled: true,
        fillColor: _cSurf,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _cBord),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _c0, width: 2),
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!_isEditing) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInputLabel('Galería del proyecto'),
              Text(
                '${_photoPaths.length} fotos',
                style: _t(13, FontWeight.w600, _c0),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        if (_photoPaths.isEmpty)
          GestureDetector(
            onTap: _saving ? null : _pickPhotos,
            child: Container(
              height: 160,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _cSurf,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: _cBord, style: BorderStyle.solid),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _c0.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.add_a_photo_rounded,
                      color: _c0,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _isEditing
                        ? 'Añadir fotos nuevas'
                        : 'Añadir fotos del trabajo',
                    style: _t(15, FontWeight.w700, _cText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Toca para seleccionar archivos',
                    style: _t(13, FontWeight.w400, _cSub),
                  ),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 140,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              itemCount: _photoPaths.length + 1,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (ctx, i) {
                if (i == _photoPaths.length) return _buildAddMorePhotosCard();
                return _buildPhotoCard(i);
              },
            ),
          ),
      ],
    );
  }

  Widget _buildPhotoCard(int i) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 120,
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.file(File(_photoPaths[i]), fit: BoxFit.cover),
          ),
        ),
        if (i == 0)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _c0,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'PRINCIPAL',
                style: _t(9, FontWeight.w900, Colors.white),
              ),
            ),
          ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: _saving ? null : () => _removePhoto(i),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
              ),
              child: const Icon(
                Icons.close_rounded,
                size: 16,
                color: Colors.redAccent,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddMorePhotosCard() {
    return GestureDetector(
      onTap: _saving ? null : _pickPhotos,
      child: Container(
        width: 100,
        height: 140,
        decoration: BoxDecoration(
          color: _cSurf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cBord),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_rounded, color: _c0, size: 32),
            SizedBox(height: 4),
            Text(
              'Añadir',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13,
                color: _cText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    final label = _isEditing ? 'ACTUALIZAR TRABAJO' : 'PUBLICAR TRABAJO';
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_cBg.withOpacity(0), _cBg],
          ),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          height: 58,
          child: ElevatedButton(
            onPressed: (_saving || (!_isEditing && _photoPaths.isEmpty))
                ? null
                : _save,
            style: ElevatedButton.styleFrom(
              backgroundColor: _c0,
              foregroundColor: Colors.white,
              elevation: 0,
              disabledBackgroundColor: _c0.withOpacity(0.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            child: _saving
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Text(
                        _uploadingPhotos
                            ? 'SUBIENDO ($_uploadProgress/${_photoPaths.length})'
                            : 'GUARDANDO...',
                        style: _t(15, FontWeight.w800, Colors.white, h: 1),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isEditing ? Icons.save_rounded : Icons.send_rounded,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(label, style: _t(15, FontWeight.w800, Colors.white)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
