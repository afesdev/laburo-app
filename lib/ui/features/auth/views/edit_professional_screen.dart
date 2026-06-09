import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/repositories/auth_repository.dart';
import 'package:oficiosapp/data/repositories/categoria_repository.dart';
import 'package:oficiosapp/data/models/categoria.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'ubicacion_form_screen.dart';

// ─── Paleta ───────────────────────────────────────────────────────────────────
const _c0 = Color(0xFF4F6EF7); // azul índigo – primario
const _c2 = Color(0xFFEEF2FF); // azul índigo claro – fondo ícono
const _cBg = Color(0xFFF4F6FB); // fondo general
const _cSurf = Color(0xFFFFFFFF); // superficie de tarjetas
const _cBord = Color(0xFFE4E8F4); // bordes
const _cText = Color(0xFF1A1D2E); // texto principal
const _cSub = Color(0xFF6B7280); // texto secundario
const _cGreen = Color(0xFF10B981); // verde – verificado / activo

// ─── Tipografía helper ────────────────────────────────────────────────────────
TextStyle _t(double sz, FontWeight w, Color c, {double? h, double? ls}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );

class EditProfessionalScreen extends StatefulWidget {
  const EditProfessionalScreen({super.key});

  @override
  State<EditProfessionalScreen> createState() => _EditProfessionalScreenState();
}

class _EditProfessionalScreenState extends State<EditProfessionalScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _saving = false;

  // Basic fields
  late TextEditingController _ciudadCtrl;
  late TextEditingController _descripcionCtrl;
  int? _categoriaId;

  // Photo
  String? _fotoUrl;
  bool _isUploading = false;
  final _picker = ImagePicker();

  // Servicios
  final _servicios = <_ServicioItem>[];

  // Horarios
  final _horarios = <_HorarioItem>[];

  // Enlaces
  final _enlaces = <_EnlaceItem>[];
  
  // Ubicaciones
  final _ubicaciones = <_UbicacionItem>[];

  List<Categoria> _categorias = [];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthViewModel>().user;
    final p = user?.profesional;

    _ciudadCtrl = TextEditingController(text: p?.ciudad ?? '');
    _descripcionCtrl = TextEditingController(text: p?.descripcionPerfil ?? '');
    _fotoUrl = p?.fotoPerfilUrl;
    _categoriaId = p?.categoriaId;

    if (p?.servicios != null) {
      for (final s in p!.servicios!) {
        _servicios.add(
          _ServicioItem(s.nombre, s.descripcion ?? '', s.duracionEstimadaMin),
        );
      }
    }
    if (p?.horariosAtencion != null) {
      for (final h in p!.horariosAtencion!) {
        _horarios.add(
          _HorarioItem(h.diaSemana, h.horaApertura, h.horaCierre, h.activo),
        );
      }
    }
    if (p?.enlacesProfesionales != null) {
      for (final e in p!.enlacesProfesionales!) {
        _enlaces.add(_EnlaceItem(e.plataforma, e.url));
      }
    }
    if (p?.ubicaciones != null) {
      for (final u in p!.ubicaciones!) {
        _ubicaciones.add(
          _UbicacionItem(u.direccion, u.ciudad, u.estado, u.pais, u.latitud, u.longitud, u.esPrincipal),
        );
      }
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final cats = await context.read<CategoriaRepository>().getAll();
      if (mounted) setState(() => _categorias = cats);
    });
  }

  @override
  void dispose() {
    _ciudadCtrl.dispose();
    _descripcionCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;

    setState(() => _isUploading = true);

    try {
      final repo = context.read<AuthRepository>();
      final result = await repo.uploadPhoto(file.path);
      final url = result['url'] as String?;
      if (url != null && mounted) {
        setState(() => _fotoUrl = url);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al subir foto: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final data = <String, dynamic>{
        if (_categoriaId != null) 'categoria_id': _categoriaId,
        'ciudad': _ciudadCtrl.text.trim(),
        'descripcion_perfil': _descripcionCtrl.text.trim(),
        if (_fotoUrl != null && _fotoUrl!.isNotEmpty)
          'foto_perfil_url': _fotoUrl,
        'servicios': _servicios
            .map(
              (s) => {
                'nombre': s.nombre,
                if (s.descripcion.isNotEmpty) 'descripcion': s.descripcion,
                if (s.duracion != null) 'duracion_estimada_min': s.duracion,
              },
            )
            .toList(),
        'horarios': _horarios
            .map(
              (h) => {
                'dia_semana': h.diaSemana,
                'hora_apertura': h.apertura,
                'hora_cierre': h.cierre,
                'activo': h.activo,
              },
            )
            .toList(),
        'enlaces': _enlaces
            .map((e) => {'plataforma': e.plataforma, 'url': e.url})
            .toList(),
        'ubicaciones': _ubicaciones
            .map(
              (u) => {
                'direccion': u.direccion,
                'ciudad': u.ciudad,
                'pais': u.pais,
                if (u.estado != null && u.estado!.isNotEmpty) 'estado': u.estado,
                'latitud': u.latitud,
                'longitud': u.longitud,
                'es_principal': u.esPrincipal,
              },
            )
            .toList(),
      };

      final repo = context.read<AuthRepository>();
      await repo.updateProfessionalProfile(data);
      await context.read<AuthViewModel>().checkSession();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perfil profesional actualizado'),
            backgroundColor: _cGreen,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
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
          'Perfil Profesional',
          style: _t(18, FontWeight.w800, _cText, ls: -0.5),
        ),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: _cText,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (!_saving)
            TextButton(
              onPressed: _save,
              child: Text('Guardar', style: _t(15, FontWeight.w700, _c0)),
            )
          else
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: _c0),
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Foto de Perfil ─────────────────────────────────────────────
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 110,
                      height: 110,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ClipOval(
                        child: _fotoUrl != null
                            ? CachedNetworkImage(
                                imageUrl: _fotoUrl!,
                                fit: BoxFit.cover,
                                placeholder: (_, _) => Container(color: _c2),
                                errorWidget: (_, _, _) => _defaultAvatar(),
                              )
                            : _defaultAvatar(),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _isUploading ? null : _pickAndUpload,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _c0,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: _isUploading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // ── Datos Principales ──────────────────────────────────────────
              _sectionTitle('Datos principales'),
              _buildCard([
                _buildDropdownField(
                  label: 'Categoría',
                  icon: Icons.work_outline_rounded,
                  value: _categoriaId,
                  items: _categorias
                      .map(
                        (c) => DropdownMenuItem(
                          value: c.id,
                          child: Text(c.nombre),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setState(() => _categoriaId = v),
                ),
                const Divider(height: 32, color: _cBord),
                _buildField(
                  controller: _ciudadCtrl,
                  label: 'Ciudad',
                  icon: Icons.location_on_outlined,
                ),
                const Divider(height: 32, color: _cBord),
                _buildField(
                  controller: _descripcionCtrl,
                  label: 'Descripción / Sobre mí',
                  icon: Icons.description_outlined,
                  maxLines: 4,
                ),
                const Divider(height: 32, color: _cBord),
              ]),

              const SizedBox(height: 32),

              // ── Servicios ──────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Servicios'),
                  _addButton(
                    () => setState(
                      () => _servicios.add(_ServicioItem('', '', null)),
                    ),
                  ),
                ],
              ),
              ..._servicios.asMap().entries.map(
                (e) => _buildServicioCard(e.key, e.value),
              ),
              if (_servicios.isEmpty) _emptyState('No has agregado servicios.'),

              const SizedBox(height: 32),

              // ── Horarios ───────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Horarios de atención'),
                  _addButton(
                    () => setState(
                      () => _horarios.add(
                        _HorarioItem(1, '09:00', '18:00', true),
                      ),
                    ),
                  ),
                ],
              ),
              ..._horarios.asMap().entries.map(
                (e) => _buildHorarioCard(e.key, e.value),
              ),
              if (_horarios.isEmpty)
                _emptyState('No has configurado horarios.'),

              const SizedBox(height: 32),

              // ── Ubicaciones ──────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Ubicaciones'),
                  _addButton(() => _showUbicacionForm(null)),
                ],
              ),
              ..._ubicaciones.asMap().entries.map(
                (e) => _buildUbicacionCard(e.key, e.value),
              ),
              if (_ubicaciones.isEmpty)
                _emptyState('No has agregado ubicaciones.'),

              const SizedBox(height: 32),

              // ── Enlaces ────────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _sectionTitle('Enlaces de contacto'),
                  _addButton(
                    () => setState(() => _enlaces.add(_EnlaceItem('', ''))),
                  ),
                ],
              ),
              ..._enlaces.asMap().entries.map(
                (e) => _buildEnlaceCard(e.key, e.value),
              ),
              if (_enlaces.isEmpty) _emptyState('No hay enlaces externos.'),

              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(title, style: _t(16, FontWeight.w800, _cText)),
    );
  }

  Widget _addButton(VoidCallback onTap) {
    return IconButton(
      onPressed: onTap,
      icon: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: _c0.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.add_rounded, color: _c0, size: 20),
      ),
    );
  }

  Widget _emptyState(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cSurf.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cBord, style: BorderStyle.none),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: _t(14, FontWeight.w400, _cSub),
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cSurf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cBord),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: _t(11, FontWeight.w700, _cSub, ls: 0.5),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: _t(15, FontWeight.w600, _cText),
          decoration: InputDecoration(
            prefixIcon: Container(
              margin: const EdgeInsets.only(right: 12),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _c2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: _c0, size: 18),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 40),
            isDense: true,
            border: InputBorder.none,
            errorStyle: _t(12, FontWeight.w500, Colors.redAccent),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required int? value,
    required List<DropdownMenuItem<int>> items,
    required Function(int?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: _t(11, FontWeight.w700, _cSub, ls: 0.5),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<int>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          style: _t(15, FontWeight.w600, _cText),
          decoration: InputDecoration(
            prefixIcon: Container(
              margin: const EdgeInsets.only(right: 12),
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _c2,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: _c0, size: 18),
            ),
            prefixIconConstraints: const BoxConstraints(minWidth: 40),
            isDense: true,
            border: InputBorder.none,
          ),
        ),
      ],
    );
  }

  Widget _buildServicioCard(int index, _ServicioItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cSurf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cBord),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.nombre,
                  style: _t(15, FontWeight.w700, _cText),
                  decoration: const InputDecoration(
                    hintText: 'Nombre del servicio',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (v) => item.nombre = v,
                ),
              ),
              IconButton(
                onPressed: () => setState(() => _servicios.removeAt(index)),
                icon: const Icon(
                  Icons.remove_circle_outline_rounded,
                  color: Colors.redAccent,
                  size: 20,
                ),
              ),
            ],
          ),
          const Divider(color: _cBord),
          TextFormField(
            initialValue: item.descripcion,
            style: _t(14, FontWeight.w400, _cSub),
            decoration: const InputDecoration(
              hintText: 'Descripción breve',
              border: InputBorder.none,
              isDense: true,
            ),
            onChanged: (v) => item.descripcion = v,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.timer_outlined, color: _cSub, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  initialValue: item.duracion?.toString() ?? '',
                  style: _t(14, FontWeight.w600, _cText),
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: 'Minutos aprox.',
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (v) => item.duracion = int.tryParse(v),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHorarioCard(int index, _HorarioItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cSurf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cBord),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButton<int>(
                  value: item.diaSemana,
                  underline: const SizedBox(),
                  isExpanded: true,
                  style: _t(15, FontWeight.w700, _cText),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Lunes')),
                    DropdownMenuItem(value: 2, child: Text('Martes')),
                    DropdownMenuItem(value: 3, child: Text('Miércoles')),
                    DropdownMenuItem(value: 4, child: Text('Jueves')),
                    DropdownMenuItem(value: 5, child: Text('Viernes')),
                    DropdownMenuItem(value: 6, child: Text('Sábado')),
                    DropdownMenuItem(value: 7, child: Text('Domingo')),
                  ],
                  onChanged: (v) => setState(() => item.diaSemana = v!),
                ),
              ),
              Switch(
                value: item.activo,
                activeThumbColor: _cGreen,
                onChanged: (v) => setState(() => item.activo = v),
              ),
              IconButton(
                onPressed: () => setState(() => _horarios.removeAt(index)),
                icon: const Icon(
                  Icons.remove_circle_outline_rounded,
                  color: Colors.redAccent,
                  size: 20,
                ),
              ),
            ],
          ),
          const Divider(color: _cBord),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.apertura,
                  style: _t(14, FontWeight.w600, _cText),
                  decoration: InputDecoration(
                    labelText: 'Apertura',
                    labelStyle: _t(11, FontWeight.w700, _cSub),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (v) => item.apertura = v,
                ),
              ),
              const VerticalDivider(),
              Expanded(
                child: TextFormField(
                  initialValue: item.cierre,
                  style: _t(14, FontWeight.w600, _cText),
                  decoration: InputDecoration(
                    labelText: 'Cierre',
                    labelStyle: _t(11, FontWeight.w700, _cSub),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                  onChanged: (v) => item.cierre = v,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEnlaceCard(int index, _EnlaceItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _cSurf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cBord),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              initialValue: item.plataforma,
              style: _t(14, FontWeight.w700, _cText),
              decoration: const InputDecoration(
                hintText: 'Plataforma',
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: (v) => item.plataforma = v,
            ),
          ),
          const VerticalDivider(),
          Expanded(
            flex: 3,
            child: TextFormField(
              initialValue: item.url,
              style: _t(14, FontWeight.w400, _cSub),
              decoration: const InputDecoration(
                hintText: 'URL o Enlace',
                border: InputBorder.none,
                isDense: true,
              ),
              onChanged: (v) => item.url = v,
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _enlaces.removeAt(index)),
            icon: const Icon(
              Icons.remove_circle_outline_rounded,
              color: Colors.redAccent,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUbicacionCard(int index, _UbicacionItem item) {
    return GestureDetector(
      onTap: () => _showUbicacionForm(item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _cSurf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cBord),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _c2,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.location_on_rounded, color: _c0, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.direccion, style: _t(14, FontWeight.w700, _cText)),
                      const SizedBox(height: 2),
                      Text(
                        '${item.ciudad}${item.estado != null && item.estado!.isNotEmpty ? ', ${item.estado}' : ''}, ${item.pais}',
                        style: _t(12, FontWeight.w400, _cSub),
                      ),
                    ],
                  ),
                ),
                if (item.esPrincipal)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _cGreen.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Principal',
                      style: _t(10, FontWeight.w700, _cGreen),
                    ),
                  ),
                IconButton(
                  onPressed: () => setState(() => _ubicaciones.removeAt(index)),
                  icon: const Icon(
                    Icons.remove_circle_outline_rounded,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                ),
              ],
            ),
            if (item.latitud != null && item.longitud != null) ...[
              const SizedBox(height: 8),
              Text(
                '${item.latitud!.toStringAsFixed(4)}, ${item.longitud!.toStringAsFixed(4)}',
                style: _t(11, FontWeight.w400, _cSub),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showUbicacionForm(_UbicacionItem? existing) async {
    final result = await Navigator.push<UbicacionFormResult>(
      context,
      MaterialPageRoute(
        builder: (_) => UbicacionFormScreen(
          initial: existing != null
              ? UbicacionFormResult(
                  direccion: existing.direccion,
                  ciudad: existing.ciudad,
                  estado: existing.estado,
                  pais: existing.pais,
                  latitud: existing.latitud,
                  longitud: existing.longitud,
                  esPrincipal: existing.esPrincipal,
                )
              : null,
        ),
      ),
    );
    if (result != null) {
      setState(() {
        if (existing != null) {
          final idx = _ubicaciones.indexOf(existing);
          if (idx != -1) {
            _ubicaciones[idx] = _UbicacionItem(
              result.direccion,
              result.ciudad,
              result.estado,
              result.pais,
              result.latitud,
              result.longitud,
              result.esPrincipal,
            );
          }
        } else {
          _ubicaciones.add(_UbicacionItem(
            result.direccion,
            result.ciudad,
            result.estado,
            result.pais,
            result.latitud,
            result.longitud,
            result.esPrincipal,
          ));
        }
      });
    }
  }

  Widget _defaultAvatar() => Container(
    color: _c2,
    child: const Icon(Icons.person_rounded, color: _c0, size: 45),
  );
}

class _ServicioItem {
  String nombre;
  String descripcion;
  int? duracion;
  _ServicioItem(this.nombre, this.descripcion, this.duracion);
}

class _HorarioItem {
  int diaSemana;
  String apertura;
  String cierre;
  bool activo;
  _HorarioItem(this.diaSemana, this.apertura, this.cierre, this.activo);
}

class _EnlaceItem {
  String plataforma;
  String url;
  _EnlaceItem(this.plataforma, this.url);
}

class _UbicacionItem {
  String direccion;
  String ciudad;
  String? estado;
  String pais;
  double? latitud;
  double? longitud;
  bool esPrincipal;
  _UbicacionItem(this.direccion, this.ciudad, this.estado, this.pais, this.latitud, this.longitud, this.esPrincipal);
}
