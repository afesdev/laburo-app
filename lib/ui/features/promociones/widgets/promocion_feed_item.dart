import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/ui/features/promociones/view_models/promocion_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/publicacione_detail_screen.dart';
import 'package:oficiosapp/ui/core/utils/categoria_icons.dart';

const _kPrimary  = Color(0xFF4F46E5);
const _kText     = Color(0xFF18181B);
const _kMuted    = Color(0xFF71717A);
const _kBorder   = Color(0xFFE4E4E7);
const _kSurface  = Color(0xFFFFFFFF);
const _kBg       = Color(0xFFF8F9FC);
const _kPrimTint = Color(0xFFF5F3FF);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

/// Tarjeta de promoción integrada en el feed de publicaciones.
/// Puede ser un perfil patrocinado o una publicación patrocinada.
class PromocionFeedItem extends StatelessWidget {
  final Promocion promo;
  const PromocionFeedItem({super.key, required this.promo});

  @override
  Widget build(BuildContext context) {
    if (promo.esPerfil) return _PerfilPromoCard(promo: promo);
    if (promo.esPublicacion) return _PublicacionPromoCard(promo: promo);
    return const SizedBox.shrink();
  }
}

// ── Perfil patrocinado (en feed) ───────────────────────────────────────────────
class _PerfilPromoCard extends StatelessWidget {
  final Promocion promo;
  const _PerfilPromoCard({required this.promo});

  @override
  Widget build(BuildContext context) {
    final prof     = promo.profesional;
    final nombre   = prof?.usuario?.nombreCompleto ?? 'Profesional';
    final cat      = prof?.categoria?.nombre ?? '';
    final fotoUrl  = prof?.fotoPerfilUrl;
    final color    = cat.isNotEmpty ? CategoriaIcons.getColor(cat) : _kPrimary;
    final icon     = CategoriaIcons.getIcon(cat);

    return GestureDetector(
      onTap: () {
        context.read<PromocionViewModel>().registrarClic(promo.id);
        final profId = prof?.id;
        if (profId != null) {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => ProfesionalDetailScreen(profesionalId: profId)));
        }
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Banner de fondo + avatar
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: SizedBox(
                height: 90,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Fondo degradado
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            color.withValues(alpha: 0.15),
                            _kPrimary.withValues(alpha: 0.08),
                          ],
                        ),
                      ),
                    ),
                    // Badge patrocinado
                    Positioned(
                      top: 10, right: 12,
                      child: _SponsoredBadge(),
                    ),
                    // Avatar centrado
                    Align(
                      alignment: Alignment.center,
                      child: Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _kSurface, width: 3),
                          color: color.withValues(alpha: 0.1),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.2),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: fotoUrl != null
                            ? CachedNetworkImage(
                                imageUrl: fotoUrl,
                                fit: BoxFit.cover,
                                placeholder: (_, _) => _iconPh(icon, color),
                                errorWidget: (_, _, _) => _iconPh(icon, color))
                            : _iconPh(icon, color),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Contenido
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(nombre,
                                style: _ts(15, FontWeight.w700, _kText),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis),
                            if (cat.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: color.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(cat,
                                        style: _ts(11, FontWeight.w600, color)),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      FilledButton(
                        onPressed: () {
                          context.read<PromocionViewModel>().registrarClic(promo.id);
                          final profId = prof?.id;
                          if (profId != null) {
                            Navigator.push(context, MaterialPageRoute(
                              builder: (_) => ProfesionalDetailScreen(
                                  profesionalId: profId)));
                          }
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: _kPrimary,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 9),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          textStyle: _ts(12, FontWeight.w700, Colors.white),
                        ),
                        child: const Text('Ver perfil'),
                      ),
                    ],
                  ),
                  if (promo.promoPerfil?.mensajePersonalizado != null &&
                      promo.promoPerfil!.mensajePersonalizado!.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(promo.promoPerfil!.mensajePersonalizado!,
                        style: _ts(13, FontWeight.w400, _kMuted),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconPh(IconData icon, Color color) =>
      Container(
        color: color.withValues(alpha: 0.08),
        child: Center(child: Icon(icon, color: color, size: 28)));
}

// ── Publicación patrocinada (en feed) ─────────────────────────────────────────
class _PublicacionPromoCard extends StatelessWidget {
  final Promocion promo;
  const _PublicacionPromoCard({required this.promo});

  @override
  Widget build(BuildContext context) {
    final pub      = promo.promoPublicacion?.publicacion;
    final prof     = promo.profesional ?? pub?.profesional;
    final nombre   = prof?.usuario?.nombreCompleto ?? 'Profesional';
    final cat      = prof?.categoria?.nombre ?? '';
    final fotoUrl  = prof?.fotoPerfilUrl;
    final color    = cat.isNotEmpty ? CategoriaIcons.getColor(cat) : _kPrimary;
    final icon     = CategoriaIcons.getIcon(cat);
    // Reúne todas las imágenes disponibles de la publicación
    final imgUrls  = [
      if (pub?.imagenUrl != null) pub!.imagenUrl!,
      ...?pub?.fotos,
    ];

    void navigate() {
      context.read<PromocionViewModel>().registrarClic(promo.id);
      final pubId  = pub?.id;
      final profId = prof?.id;
      if (pubId != null) {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => PublicacioneDetailScreen(publicacioneId: pubId)));
      } else if (profId != null) {
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProfesionalDetailScreen(profesionalId: profId)));
      }
    }

    return GestureDetector(
      onTap: navigate,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
              child: Row(
                children: [
                  // Avatar
                  Container(
                    width: 42, height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withValues(alpha: 0.1),
                      border: Border.all(color: _kBorder),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: fotoUrl != null
                        ? CachedNetworkImage(imageUrl: fotoUrl, fit: BoxFit.cover,
                            placeholder: (_, _) => _iconPh(icon, color),
                            errorWidget: (_, _, _) => _iconPh(icon, color))
                        : _iconPh(icon, color),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nombre,
                            style: _ts(13, FontWeight.w700, _kText),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                        if (cat.isNotEmpty)
                          Text(cat,
                              style: _ts(11, FontWeight.w500, color),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  _SponsoredBadge(),
                ],
              ),
            ),

            // Imagen
            if (imgUrls.isNotEmpty)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                    top: Radius.zero, bottom: Radius.zero),
                child: CachedNetworkImage(
                  imageUrl: imgUrls.first,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(
                    height: 200,
                    color: color.withValues(alpha: 0.07),
                    child: Center(child: Icon(icon, color: color, size: 40)),
                  ),
                  errorWidget: (_, _, _) => Container(
                    height: 200, color: _kBg,
                    child: const Center(
                      child: Icon(Icons.broken_image_outlined,
                          color: Color(0xFFD4D4D8), size: 40)),
                  ),
                ),
              ),

            // Descripción
            if (pub?.descripcion != null && pub!.descripcion!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: Text(pub.descripcion!,
                    style: _ts(13, FontWeight.w500, _kText),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
              ),

            // Footer
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: navigate,
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: _kPrimary),
                        foregroundColor: _kPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        textStyle: _ts(12, FontWeight.w700, _kPrimary),
                      ),
                      child: const Text('Ver publicación'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconPh(IconData icon, Color color) =>
      Container(
        color: color.withValues(alpha: 0.1),
        child: Center(child: Icon(icon, color: color, size: 22)));
}

// ── Shared widgets ─────────────────────────────────────────────────────────────
class _SponsoredBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _kPrimTint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _kPrimary.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bolt_rounded, size: 10, color: _kPrimary),
          const SizedBox(width: 3),
          Text('Patrocinado', style: _ts(9, FontWeight.w700, _kPrimary)),
        ],
      ),
    );
  }
}
