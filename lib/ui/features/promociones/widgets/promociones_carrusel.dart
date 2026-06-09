import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/ui/features/promociones/view_models/promocion_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kAccent  = Color(0xFF7C3AED);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

/// Carrusel de banners promocionales (full-bleed con padding).
/// Auto-avanza cada 5 s. El usuario puede deslizar.
class PromocionesCarrusel extends StatefulWidget {
  const PromocionesCarrusel({super.key});

  @override
  State<PromocionesCarrusel> createState() => _PromocionesCarruselState();
}

class _PromocionesCarruselState extends State<PromocionesCarrusel> {
  final _pageCtrl = PageController(viewportFraction: 0.9);
  Timer?  _timer;
  int     _current = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final vm  = context.read<PromocionViewModel>();
      final len = vm.banners.length;
      if (len < 2) return;
      final next = (_current + 1) % len;
      _pageCtrl.animateToPage(next,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PromocionViewModel>();

    if (vm.loading) return _Skeleton();
    if (vm.banners.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        // Separador superior
        Container(height: 1, color: const Color(0xFFE4E4E7)),
        const SizedBox(height: 20),

        // Título sección
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
          child: Row(
            children: [
              Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.local_offer_rounded,
                    size: 15, color: Color(0xFF16A34A)),
              ),
              const SizedBox(width: 10),
              Text('Ofertas y promociones',
                  style: GoogleFonts.plusJakartaSans(
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: const Color(0xFF18181B))),
            ],
          ),
        ),

        // Carrusel
        SizedBox(
          height: 210,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: vm.banners.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (ctx, i) => _BannerCard(
              promo: vm.banners[i],
              onTap: () {
                vm.registrarClic(vm.banners[i].id);
                final profId = vm.banners[i].profesional?.id;
                if (profId != null) {
                  Navigator.push(ctx, MaterialPageRoute(
                    builder: (_) => ProfesionalDetailScreen(
                        profesionalId: profId)));
                }
              },
            ),
          ),
        ),

        // Indicadores de página
        if (vm.banners.length > 1) ...[
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(vm.banners.length, (i) {
              final active = i == _current;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: active ? 20 : 6,
                height: 6,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  color: active ? _kPrimary : const Color(0xFFD4D4D8),
                ),
              );
            }),
          ),
        ],

        const SizedBox(height: 20),
        Container(height: 1, color: const Color(0xFFE4E4E7)),
      ],
    );
  }
}

// ── Banner Card ────────────────────────────────────────────────────────────────
class _BannerCard extends StatelessWidget {
  final Promocion promo;
  final VoidCallback onTap;
  const _BannerCard({required this.promo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final prof    = promo.profesional;
    final banner  = promo.banner;
    final nombre  = banner?.titulo ?? prof?.usuario?.nombreCompleto ?? 'Profesional';
    final cat     = prof?.categoria?.nombre ?? '';
    final rawImg  = banner?.imagenUrl.trim() ?? '';
    final imgUrl  = rawImg.isNotEmpty ? rawImg : prof?.fotoPerfilUrl;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.10),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Imagen de fondo
              imgUrl != null
                  ? CachedNetworkImage(imageUrl: imgUrl, fit: BoxFit.cover,
                      placeholder: (_, _) => _gradient(),
                      errorWidget: (_, _, _) => _gradient())
                  : _gradient(),

              // Overlay gradiente
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.65),
                    ],
                    stops: const [0.35, 1.0],
                  ),
                ),
              ),

              // Badge "Patrocinado"
              Positioned(
                top: 12, right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.4), width: 1),
                    backgroundBlendMode: BlendMode.overlay,
                  ),
                  child: Text('Patrocinado',
                      style: _ts(10, FontWeight.w600, Colors.white)),
                ),
              ),

              // Contenido inferior
              Positioned(
                left: 16, right: 16, bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Categoría
                    if (cat.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: _kPrimary.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(cat, style: _ts(10, FontWeight.w700,
                            Colors.white)),
                      ),

                    // Nombre profesional
                    Text(nombre,
                        style: _ts(18, FontWeight.w800, Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),

                    const SizedBox(height: 4),

                    // Descripción o CTA
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            banner?.descripcion ?? 'Toca para ver el perfil completo',
                            style: _ts(12, FontWeight.w400,
                                Colors.white.withValues(alpha: 0.85)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('Ver perfil',
                              style: _ts(11, FontWeight.w700, _kPrimary)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _gradient() => DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [_kPrimary, _kAccent],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  );
}

// ── Skeleton ────────────────────────────────────────────────────────────────────
class _Skeleton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(height: 1, color: const Color(0xFFE4E4E7)),
        const SizedBox(height: 20),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          height: 210,
          decoration: BoxDecoration(
            color: const Color(0xFFF4F4F5),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        const SizedBox(height: 20),
        Container(height: 1, color: const Color(0xFFE4E4E7)),
      ],
    );
  }
}
