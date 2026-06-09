import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/auth/views/reset_password_screen.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kBg = Color(0xFFF8F9FC);
const _kSurface = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE4E4E7);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kSuccess = Color(0xFF059669);

TextStyle _ts(double size, FontWeight weight, Color color) =>
    GoogleFonts.plusJakartaSans(fontSize: size, fontWeight: weight, color: color);

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  String? _successMsg;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _successMsg = null);
    context.read<AuthViewModel>().clearError();
    final vm = context.read<AuthViewModel>();
    final msg = await vm.forgotPassword(_emailCtrl.text.trim());
    if (msg != null && mounted) {
      setState(() => _successMsg = msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: _kBg,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: _kText),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 40),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('¿Olvidaste tu\ncontraseña?',
                  style: _ts(30, FontWeight.w800, _kText)),
              const SizedBox(height: 10),
              Text(
                'Ingresa tu correo electrónico y te enviaremos\nun enlace para restablecer tu contraseña.',
                style: _ts(14, FontWeight.w400, _kMuted),
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                style: _ts(15, FontWeight.w500, _kText),
                decoration: InputDecoration(
                  labelText: 'Correo electrónico',
                  labelStyle: _ts(14, FontWeight.w500, _kMuted),
                  floatingLabelStyle: _ts(12, FontWeight.w600, _kPrimary),
                  prefixIcon: const Icon(Icons.email_outlined, size: 20, color: _kMuted),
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
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
                ),
                validator: (v) =>
                    (v == null || !v.contains('@')) ? 'Email inválido' : null,
              ),
              const SizedBox(height: 20),
              if (_successMsg != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 1),
                        child: Icon(Icons.check_circle_outline, size: 17, color: _kSuccess),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_successMsg!, style: _ts(13, FontWeight.w500, _kSuccess)),
                      ),
                    ],
                  ),
                ),
              Consumer<AuthViewModel>(builder: (_, vm, _) {
                if (vm.error == null) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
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
                        child: Icon(Icons.info_outline_rounded, size: 17, color: Color(0xFFEF4444)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(vm.error!, style: _ts(13, FontWeight.w500, const Color(0xFFEF4444))),
                      ),
                    ],
                  ),
                );
              }),
              Consumer<AuthViewModel>(builder: (_, vm, _) {
                return SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: vm.loading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _kPrimary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: _kPrimary.withOpacity(0.55),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: vm.loading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text('Enviar enlace', style: _ts(15.5, FontWeight.w700, Colors.white)),
                  ),
                );
              }),
              if (_successMsg != null) ...[
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ResetPasswordScreen()),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _kBorder, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(13),
                      ),
                    ),
                    child: Text('Ya tengo un código', style: _ts(15, FontWeight.w600, _kText)),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
