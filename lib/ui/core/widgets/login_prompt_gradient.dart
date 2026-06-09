import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:oficiosapp/ui/features/auth/views/login_screen.dart';

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

const _kPrimary = Color(0xFF685AFF);
const _kAccent  = Color(0xFFFF5B5B);
const _kDark    = Color(0xFF001F3D);
const _kMuted   = Color(0xFF7B8A9A);
const _kBorder  = Color(0xFFEAEAEF);

class LoginPromptGradient extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const LoginPromptGradient({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            children: [
              const Spacer(),

              // Icono
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0EEFF),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(icon, size: 38, color: _kPrimary),
              ),
              const SizedBox(height: 28),

              // Título
              Text(
                title,
                textAlign: TextAlign.center,
                style: _ts(26, FontWeight.w800, _kDark),
              ),
              const SizedBox(height: 10),

              // Subtítulo
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: _ts(15, FontWeight.w400, _kMuted).copyWith(height: 1.5),
              ),

              const SizedBox(height: 44),

              // Botón iniciar sesión
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text('Iniciar sesión', style: _ts(16, FontWeight.w700, Colors.white)),
                ),
              ),
              const SizedBox(height: 12),

              // Botón crear cuenta
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kDark,
                    side: const BorderSide(color: _kBorder, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text('Crear una cuenta', style: _ts(15, FontWeight.w600, _kDark)),
                ),
              ),

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
