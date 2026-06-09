import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:oficiosapp/ui/features/auth/views/login_screen.dart';

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

const _kPrimary = Color(0xFF685AFF);
const _kDark    = Color(0xFF001F3D);

class LoginOverlay extends StatelessWidget {
  final String message;
  final IconData icon;

  const LoginOverlay({
    super.key,
    this.message = 'Inicia sesión para continuar',
    this.icon = Icons.lock_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0EEFF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kPrimary.withValues(alpha: 0.15)),
      ),
      child: Row(
        children: [
          // Icono
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _kPrimary.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(icon, color: _kPrimary, size: 20),
          ),
          const SizedBox(width: 12),
          // Texto
          Expanded(
            child: Text(
              message,
              style: _ts(13, FontWeight.w600, _kDark),
            ),
          ),
          const SizedBox(width: 10),
          // Botón
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LoginScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: _kPrimary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                'Ingresar',
                style: _ts(12, FontWeight.w700, Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
