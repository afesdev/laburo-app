import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:geolocator/geolocator.dart';
import 'package:oficiosapp/ui/core/utils/date_utils.dart' as date_utils;
import 'package:oficiosapp/ui/features/profesionales/view_models/profesional_view_model.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/models/horario.dart';
import 'package:oficiosapp/data/models/servicio.dart';
import 'package:oficiosapp/ui/core/widgets/loading_widget.dart';
import 'package:oficiosapp/ui/core/widgets/error_widget.dart';
import 'package:oficiosapp/ui/core/widgets/collapsible_card.dart';
import 'package:oficiosapp/ui/core/widgets/pinterest_publicacion_card.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/publicacione_detail_screen.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/auth/views/login_screen.dart';
import 'package:oficiosapp/ui/features/profesionales/views/servicios_list.dart';
import 'package:oficiosapp/ui/features/profesionales/views/add_servicio_screen.dart';

const _c0 = Color(0xFF4F6EF7);
const _c2 = Color(0xFFEEF2FF);
const _cBg = Color(0xFFF4F6FB);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);
const _cGreen = Color(0xFF10B981);
const _cAmber = Color(0xFFF59E0B);

TextStyle _t(double sz, FontWeight w, Color c, {double? h, double? ls}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );

class ProfesionalDetailScreen extends StatelessWidget {
  final int profesionalId;
  const ProfesionalDetailScreen({super.key, required this.profesionalId});

  Future<void> _editServicio(
    Profesional p,
    Servicio s,
    BuildContext context,
  ) async {
    final res = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddServicioScreen(profesionalId: p.id, servicio: s),
      ),
    );
    if (res == true) {
      context.read<ProfesionalDetailViewModel>().load(p.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<ProfesionalRepository>();

    return ChangeNotifierProvider(
      create: (_) => ProfesionalDetailViewModel(repo)..load(profesionalId),
      child: Scaffold(
        backgroundColor: _cBg,
        body: Consumer<ProfesionalDetailViewModel>(
          builder: (context, vm, child) {
            if (vm.loading) {
              return const Scaffold(body: LoadingWidget());
            }
            if (vm.error != null) {
              return Scaffold(
                appBar: AppBar(backgroundColor: Colors.transparent),
                body: AppErrorWidget(message: vm.error!),
              );
            }

            final p = vm.profesional;
            if (p == null) {
              return const Scaffold(body: Center(child: Text('No data')));
            }
            final esCliente = p.usuario?.rol == 'cliente';

            return CustomScrollView(
              slivers: [
                _buildHeader(p, context),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainInfo(p),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _AboutCard(p),
                        ),
                        CollapsibleCard(
                          title: 'Contacto',
                          icon: Icons.phone_rounded,
                          child: _ContactContent(p),
                        ),
                        const SizedBox(height: 14),
                        if (p.enlacesProfesionales?.isNotEmpty == true)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: CollapsibleCard(
                              title: 'Redes y enlaces',
                              icon: Icons.link_rounded,
                              child: _EnlacesContent(p.enlacesProfesionales!),
                            ),
                          ),
                        if (p.ubicaciones?.isNotEmpty == true)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: CollapsibleCard(
                              title: 'Ubicación',
                              icon: Icons.location_on_outlined,
                              child: _UbicacionesContent(p.ubicaciones!),
                            ),
                          ),
                        _buildServiciosSection(p, context),
                        if (!esCliente)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: CollapsibleCard(
                              title: 'Horarios de atención',
                              icon: Icons.schedule_rounded,
                              child: _HorariosContent(p.horariosAtencion ?? []),
                            ),
                          ),
                        if (p.publicaciones?.isNotEmpty == true) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Trabajos realizados',
                            style: _t(18, FontWeight.w800, _cText),
                          ),
                          const SizedBox(height: 16),
                          MasonryGridView.count(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            itemCount: p.publicaciones!.length,
                            itemBuilder: (context, i) {
                              final pub = p.publicaciones![i];
                              return PinterestPublicacionCard(
                                pub: pub,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        PublicacioneDetailScreen(
                                          publicacioneId: pub.id,
                                          initialData: pub,
                                        ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        bottomNavigationBar: Consumer<ProfesionalDetailViewModel>(
          builder: (context, vm, _) => vm.profesional != null
              ? _buildContactBar(vm.profesional!, context)
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  Widget _buildHeader(Profesional p, BuildContext context) {
    return SliverAppBar(
      expandedHeight: 340,
      pinned: true,
      stretch: true,
      backgroundColor: _c0,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          backgroundColor: Colors.black.withValues(alpha: 0.2),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        stretchModes: const [StretchMode.zoomBackground],
        background: Stack(
          fit: StackFit.expand,
          children: [
            p.fotoPerfilUrl != null
                ? CachedNetworkImage(
                    imageUrl: p.fotoPerfilUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => Container(color: _c2),
                  )
                : Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [_c0, Color(0xFF7C3AED)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        p.usuario?.nombreCompleto[0].toUpperCase() ?? '?',
                        style: _t(80, FontWeight.w800, Colors.white),
                      ),
                    ),
                  ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black38, Colors.transparent],
                  stops: [0.0, 0.4],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainInfo(Profesional p) {
    final esCliente = p.usuario?.rol == 'cliente';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                p.usuario?.nombreCompleto ?? 'Profesional',
                style: _t(26, FontWeight.w800, _cText, ls: -0.5),
              ),
            ),
            if (p.verificacion?.esVerificado == true)
              const Icon(Icons.verified_rounded, color: _c0, size: 24),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            if (!esCliente) ...[
              Text(
                p.categoria?.nombre ?? '',
                style: _t(15, FontWeight.w600, _c0),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: CircleAvatar(radius: 1.5, backgroundColor: _cSub),
              ),
            ],
            Text(p.ciudad, style: _t(15, FontWeight.w500, _cSub)),
          ],
        ),
        if (!esCliente) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              _CoverageChip(ubicaciones: p.ubicaciones),
              if (p.horariosAtencion != null &&
                  p.horariosAtencion!.isNotEmpty) ...[
                const SizedBox(width: 8),
                _StatChip(
                  icon: Icons.schedule_rounded,
                  label: date_utils.isOpenNow(p.horariosAtencion!)
                      ? 'Abierto ahora'
                      : 'Cerrado ahora',
                  color: date_utils.isOpenNow(p.horariosAtencion!)
                      ? _cGreen
                      : _cSub,
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildServiciosSection(Profesional p, BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final isOwner = authVm.isLoggedIn && authVm.profesional?.id == p.id;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Servicios y Precios',
                style: _t(18, FontWeight.w800, _cText),
              ),
              if (isOwner)
                TextButton.icon(
                  onPressed: () async {
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddServicioScreen(profesionalId: p.id),
                      ),
                    );
                    if (res == true) {
                      context.read<ProfesionalDetailViewModel>().load(p.id);
                    }
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text('Añadir', style: _t(14, FontWeight.w700, _c0)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ServiciosList(
            servicios: p.servicios ?? [],
            isOwner: isOwner,
            onDelete: (id) async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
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
                        Text(
                          'Eliminar servicio',
                          style: _t(18, FontWeight.w800, _cText),
                        ),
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
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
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
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.redAccent,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Eliminar',
                                      style: _t(
                                        14,
                                        FontWeight.w700,
                                        Colors.white,
                                      ),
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
              if (confirm == true) {
                context.read<ProfesionalDetailViewModel>().removeServicio(id);
              }
            },
            onEdit: (s) => _editServicio(p, s, context),
          ),
        ],
      ),
    );
  }

  Widget _buildContactBar(Profesional p, BuildContext context) {
    final isLoggedIn = context.watch<AuthViewModel>().isLoggedIn;
    final bottomPad = MediaQuery.of(context).padding.bottom;

    if (!isLoggedIn) {
      return Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, bottomPad + 12),
        decoration: const BoxDecoration(
          color: _cSurf,
          border: Border(top: BorderSide(color: Color(0xFFEAEAEF))),
        ),
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EEFF),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF685AFF).withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_rounded,
                  color: Color(0xFF685AFF),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  'Inicia sesión para contactar',
                  style: _t(14, FontWeight.w700, const Color(0xFF685AFF)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPad + 16),
      decoration: BoxDecoration(
        color: _cSurf,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _ActionBtn(
              icon: Icons.phone_rounded,
              label: 'Llamar',
              color: _c0,
              onTap: () async {
                final uri = Uri.parse('tel:${p.usuario?.telefono}');
                if (await canLaunchUrl(uri)) await launchUrl(uri);
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _ActionBtn(
              icon: Icons.chat_bubble_rounded,
              label: 'WhatsApp',
              color: const Color(0xFF25D366),
              onTap: () async {
                final tel = p.usuario?.telefono.replaceAll(
                  RegExp(r'[^0-9]'),
                  '',
                );
                final uri = Uri.parse('https://wa.me/$tel');
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  const _StatChip({required this.icon, required this.label, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? _c0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c),
          const SizedBox(width: 6),
          Text(label, style: _t(12, FontWeight.w600, c)),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 52,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(label, style: _t(15, FontWeight.w700, Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  final Profesional p;
  const _AboutCard(this.p);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _c2,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 16,
                  color: _c0,
                ),
              ),
              const SizedBox(width: 12),
              Text('Sobre mí', style: _t(15, FontWeight.w700, _cText)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            p.descripcionPerfil?.isNotEmpty == true
                ? p.descripcionPerfil!
                : 'El profesional aún no ha añadido una descripción.',
            style: _t(
              15,
              FontWeight.w400,
              p.descripcionPerfil?.isNotEmpty == true
                  ? _cSub
                  : _cSub.withValues(alpha: 0.6),
              h: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactContent extends StatelessWidget {
  final Profesional p;
  const _ContactContent(this.p);

  @override
  Widget build(BuildContext context) {
    final user = p.usuario;
    if (user == null) return const SizedBox.shrink();
    final isLoggedIn = context.watch<AuthViewModel>().isLoggedIn;

    if (!isLoggedIn) {
      return GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF0EEFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF685AFF).withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_rounded,
                color: Color(0xFF685AFF),
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Inicia sesión para ver el contacto',
                style: _t(13, FontWeight.w700, const Color(0xFF685AFF)),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        if (user.email.isNotEmpty) ...[
          _ContactRow(
            icon: Icons.email_outlined,
            value: user.email,
            uri: 'mailto:${user.email}',
          ),
          const _D(),
        ],
        if (user.telefono.isNotEmpty)
          _ContactRow(
            icon: Icons.phone_outlined,
            value: user.telefono,
            uri: 'tel:${user.telefono}',
          ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String value;
  final String uri;
  const _ContactRow({
    required this.icon,
    required this.value,
    required this.uri,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: _cSub),
        const SizedBox(width: 10),
        Expanded(child: Text(value, style: _t(14, FontWeight.w500, _cText))),
        GestureDetector(
          onTap: () async {
            final u = Uri.parse(uri);
            if (await canLaunchUrl(u)) await launchUrl(u);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _c2,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text('Abrir', style: _t(12, FontWeight.w600, _c0)),
          ),
        ),
      ],
    );
  }
}

class _D extends StatelessWidget {
  const _D();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 6),
    child: Divider(height: 0, color: _cBord),
  );
}

class _EnlacesContent extends StatelessWidget {
  final List<dynamic> enlaces;
  const _EnlacesContent(this.enlaces);

  static const _iconMap = <String, IconData>{
    'WhatsApp': Icons.chat_bubble_rounded,
    'Facebook': Icons.facebook_rounded,
    'Instagram': Icons.camera_alt_outlined,
    'TikTok': Icons.music_note_rounded,
    'YouTube': Icons.play_circle_outline_rounded,
    'LinkedIn': Icons.business_center_rounded,
    'Sitio Web': Icons.language_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: enlaces.map((e) {
        final enl = e as dynamic;
        final plataforma = enl.plataforma as String;
        final url = enl.url as String;
        final icon = _iconMap[plataforma] ?? Icons.link_rounded;
        return GestureDetector(
          onTap: () async {
            final uri = Uri.tryParse(url);
            if (uri != null && await canLaunchUrl(uri)) {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _cSurf,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: _cBord),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 15, color: _c0),
                const SizedBox(width: 6),
                Text(plataforma, style: _t(12.5, FontWeight.w600, _cText)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _UbicacionesContent extends StatelessWidget {
  final List<dynamic> ubicaciones;
  const _UbicacionesContent(this.ubicaciones);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: ubicaciones.asMap().entries.map((e) {
        final u = e.value as dynamic;
        final isLast = e.key == ubicaciones.length - 1;
        return Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_on_outlined, size: 16, color: _c0),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if ((u.direccion as String).isNotEmpty)
                        Text(
                          u.direccion as String,
                          style: _t(14, FontWeight.w500, _cText),
                        ),
                      Text(
                        '${u.ciudad}${u.estado != null ? ', ${u.estado}' : ''}',
                        style: _t(13, FontWeight.w400, _cSub),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (!isLast) const _D(),
          ],
        );
      }).toList(),
    );
  }
}

class _HorariosContent extends StatelessWidget {
  final List<Horario> horarios;
  const _HorariosContent(this.horarios);

  @override
  Widget build(BuildContext context) {
    if (horarios.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Sin horarios registrados',
          style: _t(14, FontWeight.w400, _cSub.withValues(alpha: 0.6)),
        ),
      );
    }
    final sorted = List<Horario>.from(horarios)
      ..sort((a, b) => a.diaSemana.compareTo(b.diaSemana));
    final nowAbierto = date_utils.isOpenNow(horarios);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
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
                    nowAbierto
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 14,
                    color: nowAbierto ? _cGreen : _cSub,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    nowAbierto ? 'Abierto ahora' : 'Cerrado ahora',
                    style: _t(
                      12,
                      FontWeight.w600,
                      nowAbierto ? _cGreen : _cSub,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(sorted.length, (i) {
          final h = sorted[i];
          final isLast = i == sorted.length - 1;
          final textColor = h.activo ? _cText : _cSub.withValues(alpha: 0.5);
          final timeColor = h.activo ? _c0 : _cSub.withValues(alpha: 0.5);
          return Column(
            children: [
              Row(
                children: [
                  if (!h.activo)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        Icons.block,
                        size: 14,
                        color: _cSub.withValues(alpha: 0.4),
                      ),
                    ),
                  Expanded(
                    child: Text(
                      h.diaSemanaNombre,
                      style: _t(14, FontWeight.w500, textColor),
                    ),
                  ),
                  Text(
                    '${h.horaApertura} - ${h.horaCierre}',
                    style: _t(14, FontWeight.w700, timeColor),
                  ),
                ],
              ),
              if (!isLast) const _D(),
            ],
          );
        }),
      ],
    );
  }
}

class _CoverageChip extends StatefulWidget {
  final List<dynamic>? ubicaciones;
  const _CoverageChip({required this.ubicaciones});

  @override
  State<_CoverageChip> createState() => _CoverageChipState();
}

class _CoverageChipState extends State<_CoverageChip> {
  double? _distanciaKm;
  double? _coberturaKm;
  bool _buscando = true;

  @override
  void initState() {
    super.initState();
    _calc();
  }

  Future<void> _calc() async {
    final ubs =
        widget.ubicaciones
            ?.cast<dynamic>()
            .where((u) => u.latitud != null && u.longitud != null)
            .toList() ??
        [];

    _coberturaKm = ubs.isEmpty ? 30 : date_utils.calcCoverageKm(ubs);

    if (ubs.isEmpty) {
      if (mounted) setState(() => _buscando = false);
      return;
    }

    try {
      final ok = await Geolocator.checkPermission();
      if (ok != LocationPermission.always &&
          ok != LocationPermission.whileInUse) {
        final req = await Geolocator.requestPermission();
        if (req != LocationPermission.always &&
            req != LocationPermission.whileInUse) {
          if (mounted) setState(() => _buscando = false);
          return;
        }
      }
      final pos = await Geolocator.getCurrentPosition();
      double minDist = double.infinity;
      for (final u in ubs) {
        final d = date_utils.haversine(
          pos.latitude,
          pos.longitude,
          (u.latitud as num).toDouble(),
          (u.longitud as num).toDouble(),
        );
        if (d < minDist) minDist = d;
      }
      if (mounted) {
        setState(() {
          _distanciaKm = minDist;
          _buscando = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _buscando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_buscando) {
      return _StatChip(
        icon: Icons.map_outlined,
        label: '${_coberturaKm?.toInt() ?? 30} km cobertura',
      );
    }
    if (_distanciaKm == null) {
      return _StatChip(
        icon: Icons.map_outlined,
        label: '${_coberturaKm!.toInt()} km cobertura',
      );
    }
    final dentro = _distanciaKm! <= _coberturaKm!;
    return _StatChip(
      icon: dentro ? Icons.near_me_rounded : Icons.map_outlined,
      label: dentro
          ? 'A ${_distanciaKm!.toStringAsFixed(1)} km de ti'
          : 'Fuera de cobertura (${_coberturaKm!.toInt()} km)',
      color: dentro ? _cGreen : _cAmber,
    );
  }
}
