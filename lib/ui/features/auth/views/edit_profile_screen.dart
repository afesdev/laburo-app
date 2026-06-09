import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/repositories/auth_repository.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';

// ─── Paleta ───────────────────────────────────────────────────────────────────
const _c0 = Color(0xFF4F6EF7); // azul índigo – primario
const _c2 = Color(0xFFEEF2FF); // azul índigo claro – fondo ícono
const _cBg = Color(0xFFF4F6FB); // fondo general
const _cSurf = Color(0xFFFFFFFF); // superficie de tarjetas
const _cBord = Color(0xFFE4E8F4); // bordes
const _cText = Color(0xFF1A1D2E); // texto principal
const _cSub = Color(0xFF6B7280); // texto secundario

// ─── Tipografía helper ────────────────────────────────────────────────────────
TextStyle _t(double sz, FontWeight w, Color c, {double? h, double? ls}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _passCtrl;
  bool _saving = false;
  bool _showPass = false;
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthViewModel>().user;
    _nameCtrl = TextEditingController(text: user?.nombreCompleto ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _phoneCtrl = TextEditingController(text: user?.telefono ?? '');
    _passCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (pickedFile != null) {
      setState(() => _imageFile = File(pickedFile.path));
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final authVm = context.read<AuthViewModel>();
      final user = authVm.user;
      final repo = context.read<AuthRepository>();

      // 1. Subir foto si cambió y el usuario es profesional
      if (_imageFile != null && user?.profesional != null) {
        final res = await repo.uploadPhoto(
          _imageFile!.path,
          folder: 'profesionales',
        );
        final newUrl = res['url'];
        if (newUrl != null) {
          await repo.updateProfessionalProfile({'foto_perfil_url': newUrl});
        }
      }

      // 2. Actualizar datos básicos
      final data = <String, dynamic>{
        'nombre_completo': _nameCtrl.text.trim(),
        'email': _emailCtrl.text.trim(),
        'telefono': _phoneCtrl.text.trim(),
      };
      if (_passCtrl.text.isNotEmpty) data['password'] = _passCtrl.text;

      await repo.updateProfile(data);

      await authVm.checkSession();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Perfil actualizado correctamente'),
            backgroundColor: Color(0xFF10B981),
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
    final user = context.watch<AuthViewModel>().user;
    final photoUrl = user?.profesional?.fotoPerfilUrl;

    return Scaffold(
      backgroundColor: _cBg,
      appBar: AppBar(
        backgroundColor: _cSurf,
        surfaceTintColor: Colors.transparent,
        elevation: 0.5,
        centerTitle: true,
        title: Text(
          'Editar Perfil',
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
            children: [
              // ── Avatar con opción de editar ────────────────────────────────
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
                        child: _imageFile != null
                            ? Image.file(_imageFile!, fit: BoxFit.cover)
                            : (photoUrl != null
                                  ? CachedNetworkImage(
                                      imageUrl: photoUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (_, _) =>
                                          Container(color: _c2),
                                      errorWidget: (_, _, _) =>
                                          _defaultAvatar(),
                                    )
                                  : _defaultAvatar()),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: _c0,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                          ),
                          child: const Icon(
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

              // ── Tarjeta de Información Personal ────────────────────────────
              _buildCard([
                _buildField(
                  controller: _nameCtrl,
                  label: 'Nombre completo',
                  icon: Icons.person_outline_rounded,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Requerido' : null,
                ),
                const Divider(height: 32, color: _cBord),
                _buildField(
                  controller: _emailCtrl,
                  label: 'Correo electrónico',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Requerido';
                    if (!v.contains('@')) return 'Email inválido';
                    return null;
                  },
                ),
                const Divider(height: 32, color: _cBord),
                _buildField(
                  controller: _phoneCtrl,
                  label: 'Teléfono',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
              ]),

              const SizedBox(height: 24),

              // ── Sección de Seguridad ───────────────────────────────────────
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'Seguridad',
                    style: _t(15, FontWeight.w800, _cText),
                  ),
                ),
              ),

              _buildCard([
                _buildField(
                  controller: _passCtrl,
                  label: 'Nueva contraseña',
                  hint: 'Dejar en blanco para mantener actual',
                  icon: Icons.lock_outline_rounded,
                  isPassword: true,
                  showPassword: _showPass,
                  onTogglePassword: () =>
                      setState(() => _showPass = !_showPass),
                  validator: (v) {
                    if (v != null && v.isNotEmpty && v.length < 6) {
                      return 'Mínimo 6 caracteres';
                    }
                    return null;
                  },
                ),
              ]),

              const SizedBox(height: 40),
            ],
          ),
        ),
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
    String? hint,
    TextInputType? keyboardType,
    bool isPassword = false,
    bool? showPassword,
    VoidCallback? onTogglePassword,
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
          obscureText: isPassword && showPassword == false,
          keyboardType: keyboardType,
          style: _t(15, FontWeight.w600, _cText),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: _t(15, FontWeight.w400, _cSub.withValues(alpha: 0.4)),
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
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      showPassword! ? Icons.visibility_off : Icons.visibility,
                      color: _cSub,
                      size: 20,
                    ),
                    onPressed: onTogglePassword,
                  )
                : null,
            isDense: true,
            border: InputBorder.none,
            errorStyle: _t(12, FontWeight.w500, Colors.redAccent),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _defaultAvatar() => Container(
    color: _c2,
    child: const Icon(Icons.person_rounded, color: _c0, size: 45),
  );
}
