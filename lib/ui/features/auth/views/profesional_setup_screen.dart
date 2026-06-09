import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/repositories/categoria_repository.dart';
import 'package:oficiosapp/data/repositories/auth_repository.dart';
import 'package:oficiosapp/data/models/categoria.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/home/views/home_screen.dart';

// ── Design tokens ─────────────────────────────────────────────────────
const _kPrimary = Color(0xFF4F46E5);
const _kPrimaryTint = Color(0xFFF5F3FF);
const _kSuccess = Color(0xFF10B981);
const _kSuccessTint = Color(0xFFECFDF5);
const _kBg = Color(0xFFF8F9FC);
const _kSurface = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE4E4E7);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);

TextStyle _ts(
  double size,
  FontWeight weight,
  Color color, {
  double? ls,
  double? height,
}) => GoogleFonts.plusJakartaSans(
  fontSize: size,
  fontWeight: weight,
  color: color,
  letterSpacing: ls,
  height: height,
);

InputDecoration _fieldDeco(String hint, IconData icon) => InputDecoration(
  hintText: hint,
  hintStyle: _ts(14.5, FontWeight.w400, _kMuted),
  prefixIcon: Icon(icon, size: 20, color: _kMuted),
  filled: true,
  fillColor: _kSurface,
  border: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: _kBorder),
  ),
  enabledBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: _kBorder),
  ),
  focusedBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: _kPrimary, width: 1.5),
  ),
  errorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: Color(0xFFEF4444)),
  ),
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
);

class ProfesionalSetupScreen extends StatefulWidget {
  const ProfesionalSetupScreen({super.key});

  @override
  State<ProfesionalSetupScreen> createState() => _ProfesionalSetupScreenState();
}

class _ProfesionalSetupScreenState extends State<ProfesionalSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _ciudadCtrl = TextEditingController();
  int? _categoriaId;
  List<Categoria> _categorias = [];
  bool _loadingCats = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadCategorias();
  }

  Future<void> _loadCategorias() async {
    try {
      final cats = await context.read<CategoriaRepository>().getAll();
      if (mounted) {
        setState(() {
          _categorias = cats;
          _loadingCats = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingCats = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_categoriaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Selecciona tu profesión',
            style: _ts(14, FontWeight.w500, Colors.white),
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final data = <String, dynamic>{
        'categoria_id': _categoriaId,
        'ciudad': _ciudadCtrl.text.trim(),
      };
      await context.read<AuthRepository>().updateProfessionalProfile(data);
      await context.read<AuthViewModel>().checkSession();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
          (_) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: $e',
              style: _ts(14, FontWeight.w500, Colors.white),
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _ciudadCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 18,
                      color: _kText,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      'Configura tu perfil',
                      style: _ts(17, FontWeight.w700, _kText),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 44),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step indicator
                      _StepIndicator(current: 2, total: 2),
                      const SizedBox(height: 24),

                      // Welcome card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFF4338CA), Color(0xFF6366F1)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.construction_rounded,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '¡Casi listo!',
                                    style: _ts(
                                      18,
                                      FontWeight.w800,
                                      Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Completa tu perfil para que los clientes te encuentren',
                                    style: _ts(
                                      12.5,
                                      FontWeight.w400,
                                      Colors.white.withOpacity(0.8),
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Profesión
                      _SectionLabel(
                        label: 'Tu profesión',
                        icon: Icons.work_outline_rounded,
                      ),
                      const SizedBox(height: 10),
                      _loadingCats
                          ? Container(
                              height: 54,
                              decoration: BoxDecoration(
                                color: _kSurface,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: _kBorder),
                              ),
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: _kPrimary,
                                  ),
                                ),
                              ),
                            )
                          : DropdownButtonFormField<int>(
                              initialValue: _categoriaId,
                              hint: Text(
                                'Selecciona tu especialidad',
                                style: _ts(14.5, FontWeight.w400, _kMuted),
                              ),
                              items: _categorias
                                  .map(
                                    (c) => DropdownMenuItem(
                                      value: c.id,
                                      child: Text(
                                        c.nombre,
                                        style: _ts(15, FontWeight.w500, _kText),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) =>
                                  setState(() => _categoriaId = v),
                              style: _ts(15, FontWeight.w500, _kText),
                              icon: const Icon(
                                Icons.expand_more_rounded,
                                color: _kMuted,
                              ),
                              dropdownColor: _kSurface,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(
                                  Icons.work_outline_rounded,
                                  size: 20,
                                  color: _kMuted,
                                ),
                                filled: true,
                                fillColor: _kSurface,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(color: _kBorder),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(color: _kBorder),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(13),
                                  borderSide: const BorderSide(
                                    color: _kPrimary,
                                    width: 1.5,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 17,
                                ),
                              ),
                            ),
                      const SizedBox(height: 20),

                      // Ciudad
                      _SectionLabel(
                        label: 'Ciudad donde operas',
                        icon: Icons.location_on_outlined,
                      ),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _ciudadCtrl,
                        style: _ts(15, FontWeight.w500, _kText),
                        decoration: _fieldDeco(
                          'Ej: Bogotá, Medellín...',
                          Icons.location_on_outlined,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Requerido'
                            : null,
                      ),
                      const SizedBox(height: 20),

                      const SizedBox(height: 36),

                      // Info tip
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _kPrimaryTint,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _kPrimary.withOpacity(0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.tips_and_updates_rounded,
                              size: 18,
                              color: _kPrimary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Puedes actualizar tu perfil en cualquier momento desde tu cuenta',
                                style: _ts(
                                  12.5,
                                  FontWeight.w400,
                                  _kPrimary,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // CTA
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _save,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _kPrimary,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: _kPrimary.withOpacity(
                              0.55,
                            ),
                            elevation: 0,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      'Comenzar ahora',
                                      style: _ts(
                                        15.5,
                                        FontWeight.w700,
                                        Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    const Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 18,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool optional;

  const _SectionLabel({required this.label, required this.icon, this.optional = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: _ts(14, FontWeight.w700, _kText)),
        if (optional) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: _kBg,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: _kBorder),
            ),
            child: Text('Opcional', style: _ts(10.5, FontWeight.w500, _kMuted)),
          ),
        ],
      ],
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int current;
  final int total;
  const _StepIndicator({required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ...List.generate(total, (i) {
          final active = i < current;
          final isLast = i == total - 1;
          return Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: active ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: active ? _kPrimary : _kBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              if (!isLast) const SizedBox(width: 6),
            ],
          );
        }),
        const SizedBox(width: 10),
        Text(
          'Paso $current de $total',
          style: _ts(12, FontWeight.w500, _kMuted),
        ),
      ],
    );
  }
}
