import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/auth/views/edit_profile_screen.dart';
import 'package:oficiosapp/ui/features/auth/views/edit_professional_screen.dart';
import 'package:oficiosapp/data/models/usuario.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/models/servicio.dart';
import 'package:oficiosapp/data/models/horario.dart';
import 'package:oficiosapp/data/models/enlace_profesional.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/repositories/publicacione_repository.dart';
import 'package:oficiosapp/ui/features/promociones/views/mis_promociones_screen.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';
import 'package:oficiosapp/ui/core/utils/date_utils.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/publicacione_detail_screen.dart';
import 'package:oficiosapp/ui/core/widgets/login_prompt_gradient.dart';
import 'package:oficiosapp/ui/core/widgets/collapsible_card.dart';
import 'package:oficiosapp/ui/features/profesionales/views/servicios_list.dart';
import 'package:oficiosapp/ui/features/profesionales/views/add_servicio_screen.dart';
import 'package:oficiosapp/ui/features/verificacion/views/verificacion_solicitar_screen.dart';
import 'package:oficiosapp/ui/features/verificacion/views/admin_verificaciones_screen.dart';

// ─── Paleta ───────────────────────────────────────────────────────────────────
const _c0 = Color(0xFF4F6EF7); // azul índigo – primario
const _c2 = Color(0xFFEEF2FF); // azul índigo claro – fondo ícono
const _cBg = Color(0xFFF4F6FB); // fondo general
const _cSurf = Color(0xFFFFFFFF); // superficie de tarjetas
const _cBord = Color(0xFFE4E8F4); // bordes
const _cText = Color(0xFF1A1D2E); // texto principal
const _cSub = Color(0xFF6B7280); // texto secundario
const _cGreen = Color(0xFF10B981); // verde – verificado / activo
const _cAmber = Color(0xFFF59E0B); // ámbar – disponible

// ─── Tipografía helper ────────────────────────────────────────────────────────
TextStyle _t(double sz, FontWeight w, Color c, {double? h, double? ls}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );

// ─────────────────────────────────────────────────────────────────────────────
//  PANTALLA PRINCIPAL
// ─────────────────────────────────────────────────────────────────────────────
class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  final _scrollCtrl = ScrollController();
  // El AppBar se vuelve sólido cuando el scroll supera la altura del cover
  bool _solidAppBar = false;

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.removeListener(_onScroll);
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    // El hero mide aprox. coverH + safe area. En cuanto el cover desaparece
    // (scroll > 120) fijamos el AppBar con color sólido.
    final solid = _scrollCtrl.offset > 120;
    if (solid != _solidAppBar) setState(() => _solidAppBar = solid);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;

    if (user == null) {
      return const LoginPromptGradient(
        icon: Icons.person_outline_rounded,
        title: 'Sesión cerrada',
        subtitle:
            'Inicia sesión para ver tu perfil\ny gestionar tus publicaciones',
      );
    }

    final p = user.profesional;

    return Scaffold(
      backgroundColor: _cBg,
      extendBodyBehindAppBar: true,
      // ── AppBar que cambia según el scroll ──────────────────────────────
      appBar: _TopBar(user: user, solid: _solidAppBar),
      body: SingleChildScrollView(
        controller: _scrollCtrl,
        padding: const EdgeInsets.only(bottom: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ProfileHeader(user: user, profesional: p),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _StatsRow(profesional: p),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p != null) ...[
                    _SobreMiCard(profesional: p),
                    const SizedBox(height: 24),
                  ],
                  if (p != null) ...[
                    _ServiciosSection(profesional: p),
                    const SizedBox(height: 24),
                  ],
                  CollapsibleCard(
                    title: 'Contacto',
                    icon: Icons.person_rounded,
                    child: _ContactContent(user: user),
                  ),
                  const SizedBox(height: 14),
                  if (p != null) ...[
                    CollapsibleCard(
                      title: 'Perfil profesional',
                      icon: Icons.work_rounded,
                      child: _ProfContent(profesional: p, user: user),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (p?.horariosAtencion?.isNotEmpty == true) ...[
                    _HorariosCard(horarios: p!.horariosAtencion!),
                    const SizedBox(height: 14),
                  ],
                  if (p?.ubicaciones?.isNotEmpty == true) ...[
                    _UbicacionesCard(profesional: p!),
                    const SizedBox(height: 14),
                  ],
                  if (p?.enlacesProfesionales?.isNotEmpty == true) ...[
                    _EnlacesCard(enlaces: p!.enlacesProfesionales!),
                    const SizedBox(height: 14),
                  ],
                  if (p != null) ...[
                    const SizedBox(height: 10),
                    _PublicacionesSection(profesionalId: p.id),
                    const SizedBox(height: 14),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TOP APP BAR  –  transparente sobre el hero, sólido al hacer scroll
// ─────────────────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget implements PreferredSizeWidget {
  const _TopBar({required this.user, required this.solid});
  final Usuario user;

  /// true = scroll ha pasado el cover → mostrar fondo sólido + texto oscuro
  final bool solid;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final iconColor = solid ? _cText : Colors.white;
    final titleColor = solid ? _cText : Colors.white;
    final bgColor = solid ? _cSurf : Colors.transparent;
    final elevation = solid ? 0.5 : 0.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: bgColor,
        boxShadow: solid
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: elevation,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: iconColor,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: _t(20, FontWeight.w800, titleColor, ls: -0.3),
          child: const Text('Mi Perfil'),
        ),
        actions: [
          _BarBtn(
            icon: Icons.edit_outlined,
            color: iconColor,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EditProfileScreen()),
            ),
          ),
          _BarBtn(
            icon: Icons.more_vert_rounded,
            color: iconColor,
            onTap: () => _openMenu(context),
          ),
          const SizedBox(width: 6),
        ],
      ),
    );
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _cSurf,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _MenuSheet(),
    );
  }
}

class _BarBtn extends StatelessWidget {
  const _BarBtn({required this.icon, required this.color, required this.onTap});
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(right: 8),
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color == Colors.white
            ? Colors.white.withValues(alpha: 0.18)
            : _c2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 18),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  BOTTOM SHEET MENU
// ─────────────────────────────────────────────────────────────────────────────
class _MenuSheet extends StatelessWidget {
  const _MenuSheet();

  @override
  Widget build(BuildContext context) {
    // Lee el usuario directamente del ViewModel para evitar snapshots obsoletos
    final user = context.watch<AuthViewModel>().user;
    final tieneProfesional = user?.profesional != null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // pill handle
            Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: _cBord,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            _MenuItem(
              icon: Icons.edit_outlined,
              color: _c0,
              label: 'Editar perfil',
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditProfileScreen()),
                );
              },
            ),
            if (tieneProfesional)
              _MenuItem(
                icon: Icons.work_outline_rounded,
                color: _c0,
                label: 'Editar perfil profesional',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditProfessionalScreen()),
                  );
                },
              ),
            if (tieneProfesional)
              _MenuItem(
                icon: Icons.campaign_rounded,
                color: const Color(0xFF7C3AED),
                label: 'Mis Promociones',
                onTap: () {
                  final authVm = context.read<AuthViewModel>();
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MisPromocionesScreen(),
                    ),
                  ).then((_) => authVm.refreshProfile());
                },
              ),
            const Divider(height: 24, color: _cBord),
            _MenuItem(
              icon: Icons.logout_rounded,
              color: Colors.red.shade400,
              label: 'Cerrar sesión',
              labelColor: Colors.red.shade400,
              onTap: () async {
                final authVm = Provider.of<AuthViewModel>(
                  context,
                  listen: false,
                );
                final nav = Navigator.of(context);
                Navigator.pop(context);
                final ok = await showDialog<bool>(
                  context: nav.context,
                  builder: (dialogCtx) => AlertDialog(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    title: Text(
                      '¿Cerrar sesión?',
                      style: _t(17, FontWeight.w700, _cText),
                    ),
                    content: Text(
                      'Tendrás que iniciar sesión de nuevo.',
                      style: _t(14, FontWeight.w400, _cSub),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogCtx, false),
                        child: Text(
                          'Cancelar',
                          style: _t(14, FontWeight.w600, _cSub),
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(dialogCtx, true),
                        child: Text(
                          'Salir',
                          style: _t(14, FontWeight.w600, Colors.red.shade400),
                        ),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await authVm.logout();
                  nav.popUntil((route) => route.isFirst);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.icon,
    required this.color,
    required this.label,
    this.labelColor,
    required this.onTap,
  });
  final IconData icon;
  final Color color;
  final String label;
  final Color? labelColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 20),
    ),
    title: Text(label, style: _t(15, FontWeight.w600, labelColor ?? _cText)),
    onTap: onTap,
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  PROFILE HEADER – cover + foto flotante + nombre + info (layout correcto)
// ─────────────────────────────────────────────────────────────────────────────
const double _kCoverH = 190.0;
const double _kPhotoSz = 100.0;
const double _kOverlap =
    50.0; // cuánto de la foto sobresale por encima del cover

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user, required this.profesional});
  final Usuario user;
  final Profesional? profesional;

  @override
  Widget build(BuildContext context) {
    final fotoUrl = profesional?.fotoPerfilUrl;
    final categoria = profesional?.categoria?.nombre ?? _cap(user.rol);
    final verificado = profesional?.verificacion?.esVerificado == true;
    final horarios = profesional?.horariosAtencion;
    final abierto =
        horarios != null && horarios.isNotEmpty && isOpenNow(horarios);
    final topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Stack: cover (con AppBar encima) + foto que sobresale ─────────
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Cover
            SizedBox(
              height: _kCoverH + topPadding,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  fotoUrl != null
                      ? CachedNetworkImage(
                          imageUrl: fotoUrl,
                          fit: BoxFit.cover,
                          placeholder: (ctx, url) => _coverGradient(),
                          errorWidget: (ctx, url, e) => _coverGradient(),
                        )
                      : _coverGradient(),
                  // gradiente oscurecedor
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.0),
                          Colors.black.withValues(alpha: 0.5),
                        ],
                        stops: const [0.35, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Foto de perfil: empieza (_kCoverH + topPadding - _kOverlap) desde top
            Positioned(
              top: _kCoverH + topPadding - _kOverlap,
              left: 20,
              child: _PhotoWidget(
                fotoUrl: fotoUrl,
                user: user,
                verificado: verificado,
              ),
            ),
          ],
        ),

        // ── Espacio que ocupa la parte baja de la foto ────────────────────
        const SizedBox(height: _kPhotoSz - _kOverlap + 12),

        // ── Nombre, categoría, badges ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Nombre
              Text(
                user.nombreCompleto,
                style: _t(23, FontWeight.w800, _cText, ls: -0.4),
              ),
              const SizedBox(height: 4),
              // Categoría · Ciudad
              Row(
                children: [
                  Text(categoria, style: _t(14, FontWeight.w500, _cSub)),
                  if (profesional?.ciudad != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 7),
                      child: Container(
                        width: 3,
                        height: 3,
                        decoration: const BoxDecoration(
                          color: _cSub,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Text(
                      profesional!.ciudad,
                      style: _t(14, FontWeight.w500, _cSub),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              // Badges
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  if (verificado)
                    _Pill(
                      icon: Icons.verified_rounded,
                      label: 'Verificado',
                      color: _cGreen,
                    ),
                  if (abierto)
                    _Pill(
                      icon: Icons.check_circle_rounded,
                      label: 'Abierto ahora',
                      color: _cGreen,
                    )
                  else if (horarios != null && horarios.isNotEmpty)
                    _Pill(
                      icon: Icons.cancel_rounded,
                      label: 'Cerrado ahora',
                      color: _cSub,
                    ),
                  _Pill(
                    icon: Icons.badge_rounded,
                    label: _cap(user.rol),
                    color: _c0,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _coverGradient() => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3B5BDB), Color(0xFF7C3AED)],
      ),
    ),
  );
}

class _PhotoWidget extends StatelessWidget {
  const _PhotoWidget({
    required this.fotoUrl,
    required this.user,
    required this.verificado,
  });
  final String? fotoUrl;
  final Usuario user;
  final bool verificado;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: _kPhotoSz,
          height: _kPhotoSz,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: _cBg, width: 4),
            boxShadow: [
              BoxShadow(
                color: _c0.withValues(alpha: 0.22),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: fotoUrl != null
                ? CachedNetworkImage(
                    imageUrl: fotoUrl!,
                    fit: BoxFit.cover,
                    width: _kPhotoSz,
                    height: _kPhotoSz,
                    placeholder: (ctx, url) => _fallback(),
                    errorWidget: (ctx, url, e) => _fallback(),
                  )
                : _fallback(),
          ),
        ),
        if (verificado)
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(color: _cBg, shape: BoxShape.circle),
              padding: const EdgeInsets.all(3),
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: _cGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.check, color: Colors.white, size: 10),
              ),
            ),
          ),
      ],
    );
  }

  Widget _fallback() => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [_c0, Color(0xFF7C3AED)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Text(
        user.nombreCompleto.isNotEmpty
            ? user.nombreCompleto[0].toUpperCase()
            : '?',
        style: _t(36, FontWeight.w800, Colors.white),
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  STATS ROW
// ─────────────────────────────────────────────────────────────────────────────
class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.profesional});
  final Profesional? profesional;

  @override
  Widget build(BuildContext context) {
    final servicios = profesional?.servicios?.length ?? 0;
    final ciudad = profesional?.ciudad;
    final cobertura = profesional?.ubicaciones != null
        ? calcCoverageKm(profesional!.ubicaciones!)
        : null;

    return Row(
      children: [
        _Stat(
          icon: Icons.handyman_rounded,
          value: servicios > 0 ? '$servicios' : '—',
          label: 'Servicios',
          accent: _c0,
        ),
        const SizedBox(width: 10),
        _Stat(
          icon: Icons.location_on_rounded,
          value: ciudad != null
              ? (ciudad.length > 10 ? '${ciudad.substring(0, 9)}…' : ciudad)
              : '—',
          label: 'Ciudad',
          accent: _cGreen,
        ),
        const SizedBox(width: 10),
        _Stat(
          icon: Icons.radar_rounded,
          value: cobertura != null ? '${cobertura.toInt()} km' : '—',
          label: 'Cobertura',
          accent: _cAmber,
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.value,
    required this.label,
    required this.accent,
  });
  final IconData icon;
  final String value;
  final String label;
  final Color accent;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: _cSurf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cBord),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: 0.07),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, color: accent, size: 17),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: _t(17, FontWeight.w800, _cText, ls: -0.3),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(label, style: _t(11, FontWeight.w500, _cSub)),
        ],
      ),
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  SOBRE MÍ
// ─────────────────────────────────────────────────────────────────────────────
class _SobreMiCard extends StatelessWidget {
  const _SobreMiCard({required this.profesional});
  final Profesional profesional;

  @override
  Widget build(BuildContext context) {
    final desc = profesional.descripcionPerfil;
    final verificado = profesional.verificacion?.esVerificado == true;
    final horarios = profesional.horariosAtencion;
    final tieneHorarios = horarios != null && horarios.isNotEmpty;
    final abierto = tieneHorarios && isOpenNow(horarios);

    return _Card(
      title: 'Sobre mí',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            desc?.isNotEmpty == true ? desc! : 'Sin descripción disponible.',
            style: _t(14.5, FontWeight.w400, _cSub, h: 1.7),
          ),
          if (verificado || tieneHorarios) ...[
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (verificado)
                  _Pill(
                    icon: Icons.verified_rounded,
                    label: 'Identidad Verificada',
                    color: _cGreen,
                  ),
                if (tieneHorarios)
                  _Pill(
                    icon: abierto
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    label: abierto ? 'Abierto ahora' : 'Cerrado ahora',
                    color: abierto ? _cGreen : _cSub,
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SERVICIOS
// ─────────────────────────────────────────────────────────────────────────────
class _ServiciosSection extends StatefulWidget {
  const _ServiciosSection({required this.profesional});
  final Profesional profesional;

  @override
  State<_ServiciosSection> createState() => _ServiciosSectionState();
}

class _ServiciosSectionState extends State<_ServiciosSection> {
  Future<void> _addServicio() async {
    final res = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddServicioScreen(profesionalId: widget.profesional.id),
      ),
    );
    if (res == true && mounted) {
      await context.read<AuthViewModel>().refreshProfile();
    }
  }

  Future<void> _editServicio(Servicio s) async {
    final res = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddServicioScreen(
          profesionalId: widget.profesional.id,
          servicio: s,
        ),
      ),
    );
    if (res == true && mounted) {
      await context.read<AuthViewModel>().refreshProfile();
    }
  }

  Future<void> _removeServicio(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Colors.redAccent,
                  size: 30,
                ),
              ),
              const SizedBox(height: 20),
              Text('Eliminar servicio', style: _t(18, FontWeight.w800, _cText)),
              const SizedBox(height: 10),
              Text(
                '¿Estás seguro de eliminar\neste servicio?',
                style: _t(14, FontWeight.w400, _cSub),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _cBg,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: _cBord),
                        ),
                        child: Center(
                          child: Text(
                            'Cancelar',
                            style: _t(14, FontWeight.w700, _cSub),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(ctx, true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text(
                            'Eliminar',
                            style: _t(14, FontWeight.w700, Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (confirm != true) return;
    final repo = context.read<ProfesionalRepository>();
    try {
      await repo.removeServicio(id);
      if (mounted) {
        await context.read<AuthViewModel>().refreshProfile();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final currentProf = authVm.profesional;
    final servicios = currentProf?.servicios ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Servicios', style: _t(16, FontWeight.w800, _cText, ls: -0.2)),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _c2,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${servicios.length}',
                    style: _t(12, FontWeight.w700, _c0),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: _addServicio,
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text('Añadir', style: _t(14, FontWeight.w700, _c0)),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        ServiciosList(
          servicios: servicios,
          isOwner: true,
          onDelete: (id) => _removeServicio(id),
          onEdit: (s) => _editServicio(s),
        ),
      ],
    );
  }
}

// ─── Contenido: Contacto ──────────────────────────────────────────────────────
class _ContactContent extends StatelessWidget {
  const _ContactContent({required this.user});
  final Usuario user;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Row(
        icon: Icons.person_rounded,
        label: 'Nombre completo',
        value: user.nombreCompleto,
      ),
      _D(),
      _Row(
        icon: Icons.email_rounded,
        label: 'Correo electrónico',
        value: user.email,
      ),
      _D(),
      _Row(icon: Icons.phone_rounded, label: 'Teléfono', value: user.telefono),
      _D(),
      _Row(
        icon: Icons.badge_rounded,
        label: 'Tipo de cuenta',
        value: _cap(user.rol),
      ),
      if (user.estado != null) ...[
        _D(),
        _Row(
          icon: Icons.circle_rounded,
          label: 'Estado',
          value: _cap(user.estado!),
          valueColor: user.estado == 'activo' ? _cGreen : _cAmber,
        ),
      ],
      if (user.fechaRegistro != null) ...[
        _D(),
        _Row(
          icon: Icons.calendar_month_rounded,
          label: 'Miembro desde',
          value: formatDate(user.fechaRegistro!),
        ),
      ],
    ],
  );
}

// ─── Contenido: Perfil Profesional ───────────────────────────────────────────
class _ProfContent extends StatelessWidget {
  const _ProfContent({required this.profesional, required this.user});
  final Profesional profesional;
  final Usuario user;

  @override
  Widget build(BuildContext context) {
    final p = profesional;
    final v = p.verificacion;
    final esAdmin = user.rol == 'admin';
    return Column(
      children: [
        if (p.categoria != null) ...[
          _Row(
            icon: Icons.work_rounded,
            label: 'Categoría',
            value: p.categoria!.nombre,
          ),
          _D(),
        ],
        _Row(
          icon: Icons.location_city_rounded,
          label: 'Ciudad',
          value: p.ciudad,
        ),
        _D(),
        if (v != null && v.esVerificado) ...[
          _D(),
          _Row(
            icon: Icons.verified_user_rounded,
            label: 'Verificación',
            value: 'Aprobada ✓',
            valueColor: _cGreen,
          ),
          _D(),
          _Row(
            icon: Icons.article_rounded,
            label: 'Tipo de documento',
            value: v.tipoDocumento,
          ),
        ] else ...[
          _D(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: v?.esPendiente == true
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const VerificacionSolicitarScreen(),
                          ),
                        ),
                icon: Icon(
                  v == null
                      ? Icons.verified_outlined
                      : v.esPendiente
                          ? Icons.hourglass_top_rounded
                          : Icons.refresh_rounded,
                  size: 18,
                ),
                label: Text(
                  v == null
                      ? 'Verificar identidad'
                      : v.esRechazado
                          ? 'Volver a solicitar verificación'
                          : 'Verificación enviada — en revisión',
                  style: _t(13, FontWeight.w600, _c0),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: v?.esPendiente == true ? _cAmber : _c0,
                  side: BorderSide(
                    color: v?.esPendiente == true ? _cAmber : _c0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          if (v != null && v.esRechazado && v.notasAdmin != null) ...[
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                v.notasAdmin!,
                style: _t(12, FontWeight.w400, Color(0xFFDC2626)),
              ),
            ),
          ],
        ],
        if (esAdmin) ...[
          _D(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AdminVerificacionesScreen(),
                  ),
                ),
                icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
                label: Text(
                  'Administrar verificaciones',
                  style: _t(13, FontWeight.w600, _cGreen),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: _cGreen,
                  side: const BorderSide(color: _cGreen),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  HORARIOS
// ─────────────────────────────────────────────────────────────────────────────
class _HorariosCard extends StatelessWidget {
  const _HorariosCard({required this.horarios});
  final List<Horario> horarios;

  @override
  Widget build(BuildContext context) {
    final sorted = [...horarios]
      ..sort((a, b) => a.diaSemana.compareTo(b.diaSemana));
    final nowAbierto = isOpenNow(horarios);

    return _Card(
      title: 'Horarios de atención',
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: nowAbierto
              ? _cGreen.withValues(alpha: 0.1)
              : _cSub.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              nowAbierto ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 14,
              color: nowAbierto ? _cGreen : _cSub,
            ),
            const SizedBox(width: 4),
            Text(
              nowAbierto ? 'Abierto ahora' : 'Cerrado ahora',
              style: _t(12, FontWeight.w600, nowAbierto ? _cGreen : _cSub),
            ),
          ],
        ),
      ),
      child: Column(
        children: List.generate(sorted.length, (i) {
          final h = sorted[i];
          final textColor = h.activo ? _cText : _cSub.withValues(alpha: 0.5);
          final timeColor = h.activo ? _c0 : _cSub.withValues(alpha: 0.5);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 11),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: h.activo ? _c2 : _c2.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        h.activo ? Icons.schedule_rounded : Icons.block,
                        color: h.activo ? _c0 : _cSub.withValues(alpha: 0.4),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        h.diaSemanaNombre,
                        style: _t(14, FontWeight.w600, textColor),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: h.activo ? _c2 : _c2.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        h.activo
                            ? '${h.horaApertura} – ${h.horaCierre}'
                            : 'Cerrado',
                        style: _t(13, FontWeight.w600, timeColor),
                      ),
                    ),
                  ],
                ),
              ),
              if (i < sorted.length - 1)
                const Divider(height: 0, color: _cBord),
            ],
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  UBICACIONES
// ─────────────────────────────────────────────────────────────────────────────
class _UbicacionesCard extends StatelessWidget {
  const _UbicacionesCard({required this.profesional});
  final Profesional profesional;

  @override
  Widget build(BuildContext context) {
    final items = profesional.ubicaciones ?? [];
    return _Card(
      title: 'Ubicaciones',
      child: Column(
        children: List.generate(items.length, (i) {
          final u = items[i];
          return Column(
            children: [
              _Row(
                icon: u.esPrincipal ? Icons.home_rounded : Icons.place_rounded,
                label: u.esPrincipal
                    ? 'Dirección principal'
                    : '${u.ciudad}, ${u.pais}',
                value: u.direccion,
                iconColor: u.esPrincipal ? _c0 : _cSub,
              ),
              if (i < items.length - 1) _D(),
            ],
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ENLACES
// ─────────────────────────────────────────────────────────────────────────────
class _EnlacesCard extends StatelessWidget {
  const _EnlacesCard({required this.enlaces});
  final List<EnlaceProfesional> enlaces;

  static IconData _icon(String p) {
    final s = p.toLowerCase();
    if (s.contains('whatsapp')) return Icons.chat_bubble_rounded;
    if (s.contains('instagram')) return Icons.camera_alt_rounded;
    if (s.contains('facebook')) return Icons.facebook_rounded;
    if (s.contains('linkedin')) return Icons.work_rounded;
    if (s.contains('twitter') || s.contains('x.com')) {
      return Icons.alternate_email_rounded;
    }
    if (s.contains('youtube')) {
      return Icons.play_circle_rounded;
    }
    return Icons.language_rounded;
  }

  static Color _color(String p) {
    final s = p.toLowerCase();
    if (s.contains('whatsapp')) return const Color(0xFF25D366);
    if (s.contains('instagram')) return const Color(0xFFE1306C);
    if (s.contains('facebook')) return const Color(0xFF1877F2);
    if (s.contains('linkedin')) return const Color(0xFF0A66C2);
    if (s.contains('youtube')) return const Color(0xFFFF0000);
    return _c0;
  }

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: 'Redes y enlaces',
      child: Column(
        children: List.generate(enlaces.length, (i) {
          final e = enlaces[i];
          final col = _color(e.plataforma);
          return Column(
            children: [
              InkWell(
                onTap: () async {
                  final uri = Uri.parse(e.url);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: col.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(_icon(e.plataforma), color: col, size: 19),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              e.plataforma,
                              style: _t(14, FontWeight.w600, _cText),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              e.url,
                              style: _t(12, FontWeight.w400, _cSub),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: _cSub,
                      ),
                    ],
                  ),
                ),
              ),
              if (i < enlaces.length - 1)
                const Divider(height: 0, color: _cBord),
            ],
          );
        }),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  COMPONENTES COMUNES
// ─────────────────────────────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({required this.title, this.trailing, required this.child});
  final String title;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 10, left: 2),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: _t(16, FontWeight.w800, _cText, ls: -0.2),
              ),
            ),
            ?trailing,
          ],
        ),
      ),
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: _cSurf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cBord),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.value,
    this.iconColor,
    this.valueColor,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color? iconColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 11),
    child: Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: (iconColor ?? _c0).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: iconColor ?? _c0),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: _t(11, FontWeight.w500, _cSub, ls: 0.1)),
              const SizedBox(height: 2),
              Text(value, style: _t(14, FontWeight.w600, valueColor ?? _cText)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _D extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 0, color: _cBord, indent: 44);
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(99),
      border: Border.all(color: color.withValues(alpha: 0.25)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 5),
        Text(label, style: _t(12, FontWeight.w600, color)),
      ],
    ),
  );
}

// ─────────────────────────────────────────────────────────────────────────────
//  PUBLICACIONES
// ─────────────────────────────────────────────────────────────────────────────
class _PublicacionesSection extends StatefulWidget {
  const _PublicacionesSection({required this.profesionalId});
  final int profesionalId;

  @override
  State<_PublicacionesSection> createState() => _PublicacionesSectionState();
}

class _PublicacionesSectionState extends State<_PublicacionesSection> {
  List<Publicacione> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_PublicacionesSection old) {
    super.didUpdateWidget(old);
    if (old.profesionalId != widget.profesionalId) _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await context.read<PublicacioneRepository>().getByProfesional(
        widget.profesionalId,
        limit: 20,
      );
      if (mounted) {
        setState(() {
          _items = res.data;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Publicaciones',
              style: _t(16, FontWeight.w800, _cText, ls: -0.2),
            ),
            if (!_loading && _items.isNotEmpty)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _c2,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  '${_items.length}',
                  style: _t(12, FontWeight.w700, _c0),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          )
        else if (_error != null)
          _ErrorRetry(onRetry: _load, message: _error)
        else if (_items.isEmpty)
          _EmptyPubs()
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _items.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.85,
            ),
            itemBuilder: (_, i) => _PubCard(pub: _items[i]),
          ),
      ],
    );
  }
}

class _PubCard extends StatelessWidget {
  const _PubCard({required this.pub});
  final Publicacione pub;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PublicacioneDetailScreen(
            publicacioneId: pub.id,
            initialData: pub,
          ),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: _cSurf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cBord),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: pub.imagenUrl != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: pub.imagenUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          placeholder: (ctx, url) => _imgPlaceholder(),
                          errorWidget: (ctx, url, e) => _imgPlaceholder(),
                        ),
                        if (pub.promedioResenas > 0)
                          Positioned(
                            top: 8,
                            right: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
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
                                    style: _t(
                                      11,
                                      FontWeight.w700,
                                      Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    )
                  : _imgPlaceholder(),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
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
                      Icon(
                        Icons.favorite_rounded,
                        size: 12,
                        color: pub.likesCount > 0 ? Colors.redAccent : _cSub,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        '${pub.likesCount}',
                        style: _t(
                          11,
                          FontWeight.w600,
                          pub.likesCount > 0 ? Colors.redAccent : _cSub,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        Icons.star_rounded,
                        size: 12,
                        color: pub.promedioResenas > 0
                            ? const Color(0xFFFBBF24)
                            : _cSub,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        pub.promedioResenas > 0
                            ? pub.promedioResenas.toStringAsFixed(1)
                            : '0',
                        style: _t(11, FontWeight.w600, _cSub),
                      ),
                      const Spacer(),
                      if (pub.fechaCreacion != null)
                        Text(
                          formatRelativeDate(pub.fechaCreacion!),
                          style: _t(10, FontWeight.w400, _cSub),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
    color: _c2,
    child: const Center(
      child: Icon(Icons.image_outlined, color: _c0, size: 28),
    ),
  );
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.onRetry, this.message});
  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: _cSurf,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _cBord),
    ),
    child: Column(
      children: [
        Icon(Icons.wifi_off_rounded, color: _cSub, size: 32),
        const SizedBox(height: 8),
        Text('Error al cargar', style: _t(14, FontWeight.w600, _cText)),
        if (message != null) ...[
          const SizedBox(height: 4),
          Text(
            message!,
            style: _t(11, FontWeight.w400, _cSub),
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 10),
        GestureDetector(
          onTap: onRetry,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              color: _c2,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text('Reintentar', style: _t(13, FontWeight.w600, _c0)),
          ),
        ),
      ],
    ),
  );
}

class _EmptyPubs extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 28),
    decoration: BoxDecoration(
      color: _cSurf,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: _cBord),
    ),
    child: Column(
      children: [
        Icon(Icons.photo_library_outlined, color: _cSub, size: 36),
        const SizedBox(height: 10),
        Text('Aún sin publicaciones', style: _t(14, FontWeight.w600, _cText)),
        const SizedBox(height: 4),
        Text(
          'Tus trabajos aparecerán aquí',
          style: _t(13, FontWeight.w400, _cSub),
        ),
      ],
    ),
  );
}

// ─── Helper ───────────────────────────────────────────────────────────────────
String _cap(String s) =>
    s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : s;
