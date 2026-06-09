import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/home/views/home_screen.dart';
import 'package:oficiosapp/ui/features/auth/views/profesional_setup_screen.dart';
import 'package:oficiosapp/ui/features/auth/views/forgot_password_screen.dart';
import 'package:oficiosapp/ui/features/publicaciones/view_models/like_view_model.dart';
import 'package:oficiosapp/ui/features/favoritos/view_models/favorito_view_model.dart';
import 'package:oficiosapp/data/services/fcm_service.dart';

// ── Design tokens ─────────────────────────────────────────────────────
const _kPrimary     = Color(0xFF4F46E5);
const _kPrimaryTint = Color(0xFFF5F3FF);
const _kBg          = Color(0xFFF8F9FC);
const _kSurface     = Color(0xFFFFFFFF);
const _kBorder      = Color(0xFFE4E4E7);
const _kText        = Color(0xFF18181B);
const _kMuted       = Color(0xFF71717A);
const _kError       = Color(0xFFEF4444);

TextStyle _ts(double size, FontWeight weight, Color color,
    {double? ls, double? height}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: ls,
      height: height,
    );

InputDecoration _fieldDeco(String label, IconData icon) => InputDecoration(
  labelText: label,
  labelStyle: _ts(14, FontWeight.w500, _kMuted),
  floatingLabelStyle: _ts(12, FontWeight.w600, _kPrimary),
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
    borderSide: const BorderSide(color: _kError),
  ),
  focusedErrorBorder: OutlineInputBorder(
    borderRadius: BorderRadius.circular(13),
    borderSide: const BorderSide(color: _kError, width: 1.5),
  ),
  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
);

// ── Login Screen ──────────────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthViewModel>().clearError();
    final vm = context.read<AuthViewModel>();
    final ok = await vm.login(_emailCtrl.text.trim(), _passCtrl.text);
    if (ok && mounted) {
      // Precargar likes, favoritos y registrar token FCM después de un login manual
      context.read<LikeViewModel>().loadMisLikes();
      context.read<FavoritoViewModel>().load(vm.user!.id);
      context.read<FcmService>().init();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 0, 0),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      size: 18, color: _kText),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 12, 28, 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _LogoMark(),
                      const SizedBox(height: 40),
                      Text(
                        'Bienvenido\nde vuelta',
                        style: _ts(32, FontWeight.w800, _kText, ls: -0.8, height: 1.15),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Inicia sesión para continuar',
                        style: _ts(15, FontWeight.w400, _kMuted, height: 1.5),
                      ),
                      const SizedBox(height: 36),
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        style: _ts(15, FontWeight.w500, _kText),
                        decoration: _fieldDeco('Correo electrónico', Icons.email_outlined),
                        validator: (v) =>
                            (v == null || !v.contains('@')) ? 'Email inválido' : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        style: _ts(15, FontWeight.w500, _kText),
                        decoration: _fieldDeco('Contraseña', Icons.lock_outline).copyWith(
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscure
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: _kMuted,
                            ),
                            onPressed: () => setState(() => _obscure = !_obscure),
                          ),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Mínimo 6 caracteres'
                            : null,
                      ),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ForgotPasswordScreen()),
                          ),
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: Text('¿Olvidaste tu contraseña?',
                              style: _ts(13, FontWeight.w600, _kPrimary)),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Consumer<AuthViewModel>(builder: (_, vm, _) {
                        if (vm.error == null) return const SizedBox.shrink();
                        return _ErrorBanner(vm.error!);
                      }),
                      Consumer<AuthViewModel>(builder: (_, vm, _) {
                        return _PrimaryButton(
                          label: 'Iniciar sesión',
                          loading: vm.loading,
                          onTap: vm.loading ? null : _login,
                        );
                      }),
                      const SizedBox(height: 32),
                      Row(children: [
                        const Expanded(child: Divider(color: _kBorder)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Text('¿Nuevo aquí?', style: _ts(12.5, FontWeight.w400, _kMuted)),
                        ),
                        const Expanded(child: Divider(color: _kBorder)),
                      ]),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: OutlinedButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const RegisterScreen()),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: _kBorder, width: 1.5),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                            foregroundColor: _kText,
                          ),
                          child: Text('Crear una cuenta',
                              style: _ts(15, FontWeight.w600, _kText)),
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

// ── Register Screen ───────────────────────────────────────────────────
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey   = GlobalKey<FormState>();
  final _nameCtrl  = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool _obscure    = true;
  String _rol      = 'cliente';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthViewModel>().clearError();
    final vm = context.read<AuthViewModel>();
    final ok = await vm.register(
      _nameCtrl.text.trim(),
      _emailCtrl.text.trim(),
      _passCtrl.text,
      _phoneCtrl.text.trim(),
      _rol,
    );
    if (ok && mounted) {
      if (_rol == 'profesional') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ProfesionalSetupScreen()),
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomeScreen()),
          (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          children: [
            _AuthHeader(title: 'Crear cuenta'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Step indicator
                      _StepIndicator(current: 1, total: 2, label: 'Información personal'),
                      const SizedBox(height: 24),
                      Text(
                        'Cuéntanos sobre ti',
                        style: _ts(24, FontWeight.w800, _kText, ls: -0.4),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Tu información está protegida y es segura',
                        style: _ts(14, FontWeight.w400, _kMuted),
                      ),
                      const SizedBox(height: 28),
                      _FormField(
                        label: 'Nombre completo',
                        icon: Icons.person_outline_rounded,
                        ctrl: _nameCtrl,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 14),
                      _FormField(
                        label: 'Correo electrónico',
                        icon: Icons.email_outlined,
                        ctrl: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        validator: (v) =>
                            (v == null || !v.contains('@')) ? 'Email inválido' : null,
                      ),
                      const SizedBox(height: 14),
                      _FormField(
                        label: 'Teléfono',
                        icon: Icons.phone_outlined,
                        ctrl: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        validator: (v) =>
                            (v == null || v.isEmpty) ? 'Requerido' : null,
                      ),
                      const SizedBox(height: 14),
                      _FormField(
                        label: 'Contraseña',
                        icon: Icons.lock_outline,
                        ctrl: _passCtrl,
                        obscure: _obscure,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 20,
                            color: _kMuted,
                          ),
                          onPressed: () => setState(() => _obscure = !_obscure),
                        ),
                        validator: (v) => (v == null || v.length < 6)
                            ? 'Mínimo 6 caracteres'
                            : null,
                      ),
                      const SizedBox(height: 28),
                      Text('¿Cómo usarás OficiosApp?',
                          style: _ts(14.5, FontWeight.w700, _kText)),
                      const SizedBox(height: 3),
                      Text('Selecciona el tipo de cuenta que mejor te describe',
                          style: _ts(13, FontWeight.w400, _kMuted)),
                      const SizedBox(height: 14),
                      Row(children: [
                        Expanded(
                          child: _RoleCard(
                            selected: _rol == 'cliente',
                            icon: Icons.search_rounded,
                            title: 'Busco un servicio',
                            subtitle: 'Encuentra profesionales cerca de ti',
                            onTap: () => setState(() => _rol = 'cliente'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RoleCard(
                            selected: _rol == 'profesional',
                            icon: Icons.handyman_rounded,
                            title: 'Ofrezco servicios',
                            subtitle: 'Conecta con clientes nuevos',
                            onTap: () => setState(() => _rol = 'profesional'),
                          ),
                        ),
                      ]),
                      const SizedBox(height: 28),
                      Consumer<AuthViewModel>(builder: (_, vm, _) {
                        if (vm.error == null) return const SizedBox.shrink();
                        return _ErrorBanner(vm.error!);
                      }),
                      Consumer<AuthViewModel>(builder: (_, vm, _) {
                        return _PrimaryButton(
                          label: _rol == 'profesional'
                              ? 'Continuar'
                              : 'Crear cuenta',
                          loading: vm.loading,
                          onTap: vm.loading ? null : _register,
                        );
                      }),
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text.rich(TextSpan(
                            text: '¿Ya tienes cuenta? ',
                            style: _ts(13.5, FontWeight.w400, _kMuted),
                            children: [
                              TextSpan(
                                text: 'Inicia sesión',
                                style: _ts(13.5, FontWeight.w700, _kPrimary),
                              ),
                            ],
                          )),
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

// ── Shared Widgets ────────────────────────────────────────────────────

class _LogoMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF6366F1), Color(0xFF4338CA)],
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: const Icon(Icons.handyman_rounded, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('OficiosApp',
                style: _ts(20, FontWeight.w800, _kText, ls: -0.3)),
            Text('Tu plataforma de confianza',
                style: _ts(11.5, FontWeight.w400, _kMuted)),
          ],
        ),
      ],
    );
  }
}

class _AuthHeader extends StatelessWidget {
  final String title;
  const _AuthHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                size: 18, color: _kText),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Text(title,
                style: _ts(17, FontWeight.w700, _kText),
                textAlign: TextAlign.center),
          ),
          const SizedBox(width: 44),
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int current;
  final int total;
  final String label;
  const _StepIndicator({required this.current, required this.total, required this.label});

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

class _FormField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController ctrl;
  final TextInputType? keyboardType;
  final bool obscure;
  final Widget? suffixIcon;
  final String? Function(String?)? validator;

  const _FormField({
    required this.label,
    required this.icon,
    required this.ctrl,
    this.keyboardType,
    this.obscure = false,
    this.suffixIcon,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: _ts(15, FontWeight.w500, _kText),
      decoration: _fieldDeco(label, icon).copyWith(suffixIcon: suffixIcon),
      validator: validator,
    );
  }
}

class _RoleCard extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _RoleCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? _kPrimaryTint : _kSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? _kPrimary : _kBorder,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected ? _kPrimary : _kBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 19,
                  color: selected ? Colors.white : _kMuted),
            ),
            const SizedBox(height: 12),
            Text(title,
                style: _ts(13, FontWeight.w700,
                    selected ? _kPrimary : _kText)),
            const SizedBox(height: 3),
            Text(subtitle,
                style: _ts(11.5, FontWeight.w400, _kMuted),
                maxLines: 2),
            const SizedBox(height: 8),
            if (selected)
              Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      size: 14, color: _kPrimary),
                  const SizedBox(width: 4),
                  Text('Seleccionado',
                      style: _ts(11, FontWeight.w600, _kPrimary)),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF1F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECDD3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(Icons.info_outline_rounded, size: 17, color: _kError),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(message, style: _ts(13, FontWeight.w500, _kError)),
          ),
        ],
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final bool loading;
  final VoidCallback? onTap;

  const _PrimaryButton({
    required this.label,
    required this.loading,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: _kPrimary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _kPrimary.withOpacity(0.55),
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: Colors.white),
              )
            : Text(label, style: _ts(15.5, FontWeight.w700, Colors.white)),
      ),
    );
  }
}
