import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/ui/core/utils/categoria_icons.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kSurface = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE4E4E7);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kGreen = Color(0xFF10B981);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

class ProfesionalCard extends StatelessWidget {
  const ProfesionalCard({
    super.key,
    required this.profesional,
    required this.onTap,
  });

  final Profesional profesional;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nombre = profesional.usuario?.nombreCompleto ?? 'Profesional';
    final categoria = profesional.categoria?.nombre ?? '';
    final verificado = profesional.verificacion?.esVerificado == true;
    final catColor = categoria.isNotEmpty
        ? CategoriaIcons.getColor(categoria)
        : _kPrimary;
    final catIcon = categoria.isNotEmpty
        ? CategoriaIcons.getIcon(categoria)
        : Icons.work_rounded;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // ── Avatar ───────────────────────────────────────────────
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: catColor.withValues(alpha: 0.1),
              ),
              clipBehavior: Clip.antiAlias,
              child: profesional.fotoPerfilUrl != null
                  ? CachedNetworkImage(
                      imageUrl: profesional.fotoPerfilUrl!,
                      fit: BoxFit.cover,
                      placeholder: (_, _) =>
                          _AvatarFallback(nombre: nombre, color: catColor),
                      errorWidget: (_, _, _) =>
                          _AvatarFallback(nombre: nombre, color: catColor),
                    )
                  : _AvatarFallback(nombre: nombre, color: catColor),
            ),
            const SizedBox(width: 13),

            // ── Info ─────────────────────────────────────────────────
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre + verificado
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          nombre,
                          style: _ts(14.5, FontWeight.w700, _kText),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (verificado) ...[
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.verified_rounded,
                          size: 15,
                          color: _kPrimary,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Categoría con ícono de color
                  if (categoria.isNotEmpty)
                    Row(
                      children: [
                        Icon(catIcon, size: 12, color: catColor),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            categoria,
                            style: _ts(12, FontWeight.w500, catColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 6),

                  // Ciudad + disponible
                  Row(
                    children: [
                      Icon(Icons.location_on_rounded, size: 12, color: _kMuted),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          profesional.ciudad,
                          style: _ts(12, FontWeight.w400, _kMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.chevron_right_rounded, size: 18, color: _kMuted),
          ],
        ),
      ),
    );
  }
}

class _AvatarFallback extends StatelessWidget {
  const _AvatarFallback({required this.nombre, required this.color});
  final String nombre;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.65)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

