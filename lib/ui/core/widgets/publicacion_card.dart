import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/ui/core/utils/date_utils.dart';
import 'package:oficiosapp/ui/core/utils/categoria_icons.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/favoritos/view_models/favorito_view_model.dart';
import 'package:oficiosapp/ui/features/publicaciones/view_models/like_view_model.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kSurface = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE4E4E7);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

class PublicacionCard extends StatelessWidget {
  final Publicacione pub;
  final VoidCallback? onTap;
  final VoidCallback? onProfileTap;

  const PublicacionCard({
    super.key,
    required this.pub,
    this.onTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final nombre = pub.profesional?.usuario?.nombreCompleto ?? 'Profesional';
    final categoria = pub.profesional?.categoria?.nombre ?? '';
    final avatarUrl = pub.profesional?.fotoPerfilUrl;
    final extraFotos = (pub.fotos?.length ?? 0);
    final catColor = categoria.isNotEmpty
        ? CategoriaIcons.getColor(categoria)
        : _kPrimary;
    final catIcon = categoria.isNotEmpty
        ? CategoriaIcons.getIcon(categoria)
        : Icons.work_rounded;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 14),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _kBorder),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Row(
                children: [
                  // Avatar
                  GestureDetector(
                    onTap: onProfileTap,
                    child: _Avatar(
                      nombre: nombre,
                      avatarUrl: avatarUrl,
                      catColor: catColor,
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Nombre + categoría
                  Expanded(
                    child: GestureDetector(
                      onTap: onProfileTap,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _ts(13.5, FontWeight.w700, _kText),
                          ),
                          if (categoria.isNotEmpty)
                            Row(
                              children: [
                                Icon(catIcon, size: 11, color: catColor),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    categoria,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: _ts(11, FontWeight.w500, catColor),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),

                  // Fecha
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRelativeDate(pub.fechaCreacion),
                        style: _ts(11, FontWeight.w400, _kMuted),
                      ),
                      if (extraFotos > 0) ...[
                        const SizedBox(height: 4),
                        _PhotoCountChip(count: extraFotos),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // ── Imagen principal ─────────────────────────────────────
            if (pub.imagenUrl != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: CachedNetworkImage(
                          imageUrl: pub.imagenUrl!,
                          fit: BoxFit.cover,
                          placeholder: (_, _) => Container(
                            color: catColor.withValues(alpha: 0.08),
                            child: Center(
                              child: Icon(
                                catIcon,
                                color: catColor.withValues(alpha: 0.4),
                                size: 40,
                              ),
                            ),
                          ),
                          errorWidget: (_, _, _) => Container(
                            color: const Color(0xFFF4F4F5),
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: Color(0xFFD4D4D8),
                                size: 40,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Badge fotos extra
                    if (extraFotos > 1)
                      Positioned(
                        bottom: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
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
                                Icons.photo_library_outlined,
                                size: 11,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '+$extraFotos',
                                style: _ts(11, FontWeight.w600, Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

            // ── Título + descripción ──────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Text(
                pub.titulo,
                style: _ts(15, FontWeight.w700, _kText),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (pub.descripcion != null && pub.descripcion!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 5, 14, 0),
                child: Text(
                  pub.descripcion!,
                  style: _ts(
                    13,
                    FontWeight.w400,
                    _kMuted,
                  ).copyWith(height: 1.5),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

            // ── Footer: acciones + ver detalle ───────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
              child: Row(
                children: [
                  // Like button
                  _LikeButton(
                    publicacionId: pub.id,
                    feedCount: pub.likesCount,
                    feedLiked: pub.userLiked,
                  ),
                  const SizedBox(width: 4),
                  // Save button
                  _SaveButton(profesionalId: pub.profesionalId),
                  const SizedBox(width: 4),
                  // Rating badge
                  if (pub.totalResenas > 0) _RatingBadge(pub: pub),
                  const Spacer(),
                  // Ver detalle
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _kPrimary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Ver detalle',
                          style: _ts(12, FontWeight.w600, _kPrimary),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 13,
                          color: _kPrimary,
                        ),
                      ],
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
}

// ── Avatar ────────────────────────────────────────────────────────────
class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.nombre,
    required this.avatarUrl,
    required this.catColor,
  });
  final String nombre;
  final String? avatarUrl;
  final Color catColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: catColor.withValues(alpha: 0.12),
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null
          ? CachedNetworkImage(
              imageUrl: avatarUrl!,
              fit: BoxFit.cover,
              placeholder: (_, _) => _Initials(nombre: nombre, color: catColor),
              errorWidget: (_, _, _) =>
                  _Initials(nombre: nombre, color: catColor),
            )
          : _Initials(nombre: nombre, color: catColor),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.nombre, required this.color});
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
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

// ── Like button (LikeViewModel — persiste en backend) ─────────────────
class _LikeButton extends StatefulWidget {
  const _LikeButton({
    required this.publicacionId,
    required this.feedCount,
    required this.feedLiked,
  });
  final int publicacionId;
  final int feedCount;
  final bool feedLiked;

  @override
  State<_LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<_LikeButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 1.4,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final user = context.read<AuthViewModel>().user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Inicia sesión para dar me gusta',
            style: _ts(13.5, FontWeight.w500, Colors.white),
          ),
          backgroundColor: _kPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();
    _ctrl.forward().then((_) => _ctrl.reverse());

    final vm = context.read<LikeViewModel>();

    // Sembrar el estado del feed justo antes de hacer toggle, de forma que
    // el ViewModel sepa si el usuario ya había dado like (aunque loadMisLikes
    // todavía no haya respondido). Esto evita que el servidor invierta el like.
    vm.seedFromFeed(widget.publicacionId, widget.feedLiked);

    final currentCount = vm.getCount(widget.publicacionId, widget.feedCount);
    await vm.toggle(widget.publicacionId, currentCount);
  }

  @override
  Widget build(BuildContext context) {
    final likeVm = context.watch<LikeViewModel>();
    // Antes de que loadMisLikes responda usamos feedLiked del feed (fuente de
    // verdad inmediata). Una vez cargado el VM, usamos isLiked() del servidor.
    final liked = likeVm.loaded
        ? likeVm.isLiked(widget.publicacionId)
        : (likeVm.isLiked(widget.publicacionId) || widget.feedLiked);
    final count = likeVm.getCount(widget.publicacionId, widget.feedCount);

    const kRed = Color(0xFFEF4444);
    const kRedBg = Color(0xFFFFF1F2);
    const kRedBd = Color(0xFFFECDD3);
    const kNeutral = Color(0xFFF4F4F5);
    const kNeutralBd = Color(0xFFE4E4E7);

    return GestureDetector(
      onTap: _toggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: liked ? kRedBg : kNeutral,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: liked ? kRedBd : kNeutralBd),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ScaleTransition(
              scale: _scale,
              child: Icon(
                liked ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
                size: 16,
                color: liked ? kRed : _kMuted,
              ),
            ),
            const SizedBox(width: 5),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, anim) =>
                  FadeTransition(opacity: anim, child: child),
              child: Text(
                count > 0 ? '$count' : 'Me gusta',
                key: ValueKey(count),
                style: _ts(12, FontWeight.w600, liked ? kRed : _kMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Save button (persiste en FavoritoViewModel) ───────────────────────
class _SaveButton extends StatefulWidget {
  const _SaveButton({required this.profesionalId});
  final int profesionalId;

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(
      begin: 1,
      end: 1.3,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final authVm = context.read<AuthViewModel>();
    final user = authVm.user;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Inicia sesión para guardar favoritos',
            style: _ts(13.5, FontWeight.w500, Colors.white),
          ),
          backgroundColor: _kPrimary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    HapticFeedback.lightImpact();
    await _ctrl.forward();
    await _ctrl.reverse();

    if (!mounted) return;
    await context.read<FavoritoViewModel>().toggle(
      user.id,
      widget.profesionalId,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final favVm = context.watch<FavoritoViewModel>();
    final isSaved = user != null && favVm.isSaved(widget.profesionalId);

    return GestureDetector(
      onTap: _toggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSaved
              ? _kPrimary.withValues(alpha: 0.08)
              : const Color(0xFFF4F4F5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSaved
                ? _kPrimary.withValues(alpha: 0.25)
                : const Color(0xFFE4E4E7),
          ),
        ),
        child: ScaleTransition(
          scale: _scale,
          child: Icon(
            isSaved ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
            size: 16,
            color: isSaved ? _kPrimary : _kMuted,
          ),
        ),
      ),
    );
  }
}

// ── Rating badge ──────────────────────────────────────────────────────
class _RatingBadge extends StatelessWidget {
  const _RatingBadge({required this.pub});
  final Publicacione pub;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, size: 13, color: Color(0xFFF59E0B)),
          const SizedBox(width: 3),
          Text(
            pub.promedioResenas.toStringAsFixed(1),
            style: _ts(12, FontWeight.w700, const Color(0xFF92400E)),
          ),
        ],
      ),
    );
  }
}

// ── Photo count chip ──────────────────────────────────────────────────
class _PhotoCountChip extends StatelessWidget {
  const _PhotoCountChip({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F5),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFE4E4E7)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.photo_outlined, size: 10, color: _kMuted),
          const SizedBox(width: 3),
          Text('$count', style: _ts(10, FontWeight.w600, _kMuted)),
        ],
      ),
    );
  }
}
