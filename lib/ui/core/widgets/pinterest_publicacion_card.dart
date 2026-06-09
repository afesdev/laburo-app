import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/models/publicacione.dart';

const _c0 = Color(0xFF4F6EF7);
const _c2 = Color(0xFFEEF2FF);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);

TextStyle _t(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

class PinterestPublicacionCard extends StatelessWidget {
  final Publicacione pub;
  final VoidCallback? onTap;

  const PinterestPublicacionCard({super.key, required this.pub, this.onTap});

  @override
  Widget build(BuildContext context) {
    final profesionalNombre =
        pub.profesional?.usuario?.nombreCompleto ?? 'Profesional';
    final avatarUrl = pub.profesional?.fotoPerfilUrl;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Imagen (Alto variable implícito por Masonry) ───────────────────
          if (pub.imagenUrl != null)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: CachedNetworkImage(
                    imageUrl: pub.imagenUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: _c2,
                      height: 150,
                      child: const Center(
                        child: Icon(Icons.image_outlined, color: _c0, size: 30),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: _c2,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image_outlined,
                          color: _cSub,
                          size: 30,
                        ),
                      ),
                    ),
                  ),
                ),
                if (pub.totalResenas > 0)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 11,
                            color: Color(0xFFFBBF24),
                          ),
                          const SizedBox(width: 3),
                          Text(
                            pub.promedioResenas.toStringAsFixed(1),
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

          // ── Título y Info ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pub.titulo,
                  style: _t(13, FontWeight.w700, _cText),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: _c2,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: avatarUrl != null
                          ? CachedNetworkImage(
                              imageUrl: avatarUrl,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) => Center(
                                child: Text(
                                  profesionalNombre[0].toUpperCase(),
                                  style: _t(8, FontWeight.w700, _c0),
                                ),
                              ),
                            )
                          : Center(
                              child: Text(
                                profesionalNombre[0].toUpperCase(),
                                style: _t(8, FontWeight.w700, _c0),
                              ),
                            ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        profesionalNombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: _t(11, FontWeight.w500, _cSub),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
