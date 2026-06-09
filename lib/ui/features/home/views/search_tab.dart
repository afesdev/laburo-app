import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/models/categoria.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';
import 'package:oficiosapp/ui/core/utils/categoria_icons.dart';
import 'package:oficiosapp/ui/features/home/view_models/home_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/view_models/profesional_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_list_screen.dart';
import 'package:oficiosapp/ui/features/profesionales/views/map_nearby_screen.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/publicaciones_by_category_screen.dart';
import 'package:geolocator/geolocator.dart';

// ── Design tokens ─────────────────────────────────────────────────────
const _kPrimary  = Color(0xFF4F46E5);
const _kBg       = Color(0xFFF8F9FC);
const _kSurface  = Color(0xFFFFFFFF);
const _kBorder   = Color(0xFFE4E4E7);
const _kText     = Color(0xFF18181B);
const _kMuted    = Color(0xFF71717A);
const _kGreen    = Color(0xFF10B981);

TextStyle _ts(double sz, FontWeight w, Color c,
    {double? h, double? ls}) =>
    GoogleFonts.plusJakartaSans(
        fontSize: sz, fontWeight: w, color: c, height: h, letterSpacing: ls);

// ─────────────────────────────────────────────────────────────────────
class SearchTab extends StatefulWidget {
  const SearchTab({super.key});

  @override
  State<SearchTab> createState() => _SearchTabState();
}

class _SearchTabState extends State<SearchTab> {
  final _ctrl  = TextEditingController();
  final _focus = FocusNode();
  bool _focused  = false;
  String _query  = '';
  List<_CiudadItem> _ciudades = [];

  ProfesionalListViewModel? _searchVm;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final homeVm = context.read<HomeViewModel>();
      homeVm.load();
      _searchVm = ProfesionalListViewModel(context.read<ProfesionalRepository>());
      _loadCiudades();
    });
    _focus.addListener(() {
      if (mounted) setState(() => _focused = _focus.hasFocus);
    });
  }

  Future<void> _loadCiudades() async {
    try {
      final repo = context.read<ProfesionalRepository>();
      final items = await repo.getFrequentCities();
      if (mounted) {
        setState(() => _ciudades = items
            .map((e) => _CiudadItem(ciudad: e['ciudad'] as String, count: e['count'] as int))
            .take(5)
            .toList());
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    setState(() => _query = v.trim());
    if (v.trim().length >= 2) {
      _searchVm
        ?..setFilters(q: v.trim())
        ..load();
    }
  }

  void _clearSearch() {
    _ctrl.clear();
    setState(() => _query = '');
    _focus.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Explorar',
                      style: _ts(28, FontWeight.w800, _kText, ls: -0.6)),
                  const SizedBox(height: 2),
                  Text('Encuentra el profesional que necesitas',
                      style: _ts(14, FontWeight.w400, _kMuted)),
                ],
              ),
            ),

            // ── Search bar ─────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 18),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                decoration: BoxDecoration(
                  color: _kSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _focused ? _kPrimary : _kBorder,
                    width: _focused ? 1.5 : 1,
                  ),
                  boxShadow: _focused
                      ? [BoxShadow(
                          color: _kPrimary.withValues(alpha: 0.1),
                          blurRadius: 14,
                          offset: const Offset(0, 4),
                        )]
                      : [BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        )],
                ),
                child: TextField(
                  controller: _ctrl,
                  focusNode: _focus,
                  onChanged: _onChanged,
                  style: _ts(15, FontWeight.w500, _kText),
                  decoration: InputDecoration(
                    hintText: 'Ciudad, nombre o especialidad...',
                    hintStyle: _ts(15, FontWeight.w400, _kMuted),
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: _focused ? _kPrimary : _kMuted,
                      size: 21,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.close_rounded,
                                color: _kMuted, size: 18),
                            onPressed: _clearSearch,
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 4),
                  ),
                ),
              ),
            ),

            // ── Contenido dinámico ─────────────────────────────────
            Expanded(
              child: _query.length >= 2
                  ? _ResultsView(vm: _searchVm, query: _query)
                  : _DiscoverView(ciudades: _ciudades, onCategoryTap: _clearSearch),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
//  VISTA DISCOVER
// ─────────────────────────────────────────────────────────────────────
class _DiscoverView extends StatelessWidget {
  const _DiscoverView({required this.ciudades, required this.onCategoryTap});
  final List<_CiudadItem> ciudades;
  final VoidCallback onCategoryTap;

  @override
  Widget build(BuildContext context) {
    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        return ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            // ── Quick chips ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 3, height: 14,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: _kPrimary,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Text('Búsquedas frecuentes',
                        style: _ts(14, FontWeight.w700, _kText)),
                  ]),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    _CercaChip(),
                    ...ciudades.map((c) => _QuickChip(
                      label: c.ciudad,
                      icon: Icons.location_on_rounded,
                      isCity: true,
                    )),
                    const _QuickChip(label: 'Plomería',    icon: Icons.plumbing,                isCity: false),
                    const _QuickChip(label: 'Electricista',icon: Icons.electrical_services,     isCity: false),
                    const _QuickChip(label: 'Pintura',     icon: Icons.format_paint_rounded,    isCity: false),
                  ]),
                ],
              ),
            ),

            // ── Section header categorías ──────────────────────────
            if (vm.loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: _kPrimary),
                ),
              )
            else if (vm.categorias.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(children: [
                      Container(
                        width: 3, height: 14,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          color: _kPrimary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      Text('Categorías',
                          style: _ts(14, FontWeight.w700, _kText)),
                    ]),
                    GestureDetector(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(
                              builder: (_) => const ProfesionalListScreen())),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: _kPrimary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text('Ver todos',
                            style: _ts(12, FontWeight.w600, _kPrimary)),
                      ),
                    ),
                  ],
                ),
              ),

              // Grid 4 columnas
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 0.82,
                ),
                itemCount: vm.categorias.length,
                itemBuilder: (context, i) =>
                    _CategoryCard(cat: vm.categorias[i]),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ── Quick chip ────────────────────────────────────────────────────────
class _QuickChip extends StatelessWidget {
  const _QuickChip({
    required this.label,
    required this.icon,
    required this.isCity,
  });
  final String label;
  final IconData icon;
  final bool isCity;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProfesionalListScreen(
            ciudad: isCity ? label : null,
            titulo: label,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: _kBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13,
              color: isCity ? _kGreen : _kPrimary),
          const SizedBox(width: 5),
          Text(label, style: _ts(12.5, FontWeight.w500, _kText)),
        ]),
      ),
    );
  }
}

// ── Category card (grid 4 col) ────────────────────────────────────────
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.cat});
  final Categoria cat;

  @override
  Widget build(BuildContext context) {
    final accent = CategoriaIcons.getColor(cat.nombre);
    final icon   = CategoriaIcons.getIcon(cat.nombre);

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PublicacionesByCategoryScreen(categoria: cat),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: _kSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(height: 7),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                cat.nombre,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: _ts(10, FontWeight.w600, _kText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────
//  VISTA DE RESULTADOS
// ─────────────────────────────────────────────────────────────────────
class _ResultsView extends StatelessWidget {
  const _ResultsView({required this.vm, required this.query});
  final ProfesionalListViewModel? vm;
  final String query;

  @override
  Widget build(BuildContext context) {
    if (vm == null) {
      return const Center(
          child: CircularProgressIndicator(strokeWidth: 2, color: _kPrimary));
    }

    return ListenableBuilder(
      listenable: vm!,
      builder: (context, _) {
        if (vm!.loading) {
          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            itemCount: 4,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, _) => const _SkeletonCard(),
          );
        }

        if (vm!.error != null) {
          return _StateView(
            icon: Icons.wifi_off_rounded,
            title: 'Sin conexión',
            subtitle: vm!.error!,
            action: _ActionBtn(label: 'Reintentar', onTap: vm!.load),
          );
        }

        if (vm!.items.isEmpty) {
          return _StateView(
            icon: Icons.person_search_rounded,
            title: 'Sin resultados',
            subtitle: 'No encontramos profesionales para "$query".\nIntenta con otra ciudad o especialidad.',
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _kPrimary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${vm!.items.length} resultado${vm!.items.length == 1 ? '' : 's'}',
                    style: _ts(12, FontWeight.w600, _kPrimary),
                  ),
                ),
                const SizedBox(width: 8),
                Text('en "$query"',
                    style: _ts(12, FontWeight.w400, _kMuted)),
              ]),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
                itemCount: vm!.items.length + (vm!.hasMore ? 1 : 0),
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  if (i == vm!.items.length) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: _kPrimary),
                      ),
                    );
                  }
                  final prof = vm!.items[i];
                  return _ProfCard(
                    prof: prof,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ProfesionalDetailScreen(profesionalId: prof.id),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// ── Professional result card ──────────────────────────────────────────
class _ProfCard extends StatelessWidget {
  const _ProfCard({required this.prof, required this.onTap});
  final Profesional prof;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final nombre     = prof.usuario?.nombreCompleto ?? 'Profesional';
    final categoria  = prof.categoria?.nombre ?? '';
    final verificado = prof.verificacion?.esVerificado == true;
    final catColor   = categoria.isNotEmpty
        ? CategoriaIcons.getColor(categoria)
        : _kPrimary;
    final catIcon    = categoria.isNotEmpty
        ? CategoriaIcons.getIcon(categoria)
        : Icons.work_rounded;

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
        child: Row(children: [
          // Avatar
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: catColor.withValues(alpha: 0.1),
            ),
            clipBehavior: Clip.antiAlias,
            child: prof.fotoPerfilUrl != null
                ? CachedNetworkImage(
                    imageUrl: prof.fotoPerfilUrl!,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => _AvatarFallback(
                        nombre: nombre, color: catColor),
                    errorWidget: (ctx, url, err) => _AvatarFallback(
                        nombre: nombre, color: catColor),
                  )
                : _AvatarFallback(nombre: nombre, color: catColor),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(nombre,
                        style: _ts(14, FontWeight.w700, _kText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  if (verificado) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.verified_rounded,
                        size: 14, color: _kPrimary),
                  ],
                ]),
                const SizedBox(height: 4),

                // Categoría con ícono
                if (categoria.isNotEmpty)
                  Row(children: [
                    Icon(catIcon, size: 12, color: catColor),
                    const SizedBox(width: 4),
                    Text(categoria,
                        style: _ts(12, FontWeight.w500, catColor)),
                  ]),

                const SizedBox(height: 6),
                Row(children: [
                  Icon(Icons.location_on_rounded,
                      size: 12, color: _kMuted),
                  const SizedBox(width: 3),
                  Expanded(
                    child: Text(prof.ciudad,
                        style: _ts(11.5, FontWeight.w400, _kMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                  ),
                  ]),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded,
              size: 18, color: _kMuted),
        ]),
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
          colors: [color, color.withValues(alpha: 0.6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Text(
          nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
          style: _ts(22, FontWeight.w800, Colors.white),
        ),
      ),
    );
  }
}

// ── Skeleton card ─────────────────────────────────────────────────────
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _kSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _kBorder),
      ),
      child: Row(children: [
        _Shimmer(width: 58, height: 58, radius: 14),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Shimmer(width: 130, height: 13, radius: 6),
              const SizedBox(height: 8),
              _Shimmer(width: 80, height: 11, radius: 5),
              const SizedBox(height: 8),
              _Shimmer(width: 100, height: 11, radius: 5),
            ],
          ),
        ),
      ]),
    );
  }
}

class _Shimmer extends StatefulWidget {
  const _Shimmer(
      {required this.width, required this.height, required this.radius});
  final double width;
  final double height;
  final double radius;

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 0.85)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, _) => Opacity(
        opacity: _anim.value,
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: _kBorder,
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      ),
    );
  }
}

// ── State view (empty / error) ────────────────────────────────────────
class _StateView extends StatelessWidget {
  const _StateView({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(36),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: _kPrimary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: _kPrimary, size: 34),
          ),
          const SizedBox(height: 18),
          Text(title,
              style: _ts(17, FontWeight.w700, _kText),
              textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(subtitle,
              style: _ts(13.5, FontWeight.w400, _kMuted, h: 1.5),
              textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 20),
            action!,
          ],
        ]),
      ),
    );
  }
}

class _CercaChip extends StatefulWidget {
  @override
  State<_CercaChip> createState() => _CercaChipState();
}

class _CercaChipState extends State<_CercaChip> {
  bool _busy = false;

  Future<void> _onTap() async {
    setState(() => _busy = true);
    try {
      final ok = await Geolocator.checkPermission();
      if (ok != LocationPermission.always && ok != LocationPermission.whileInUse) {
        final req = await Geolocator.requestPermission();
        if (req != LocationPermission.always && req != LocationPermission.whileInUse) {
          if (mounted) setState(() => _busy = false);
          return;
        }
      }
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      Navigator.push(context, MaterialPageRoute(
        builder: (_) => MapNearbyScreen(
          repo: context.read<ProfesionalRepository>(),
          lat: pos.latitude,
          lng: pos.longitude,
        ),
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo obtener la ubicación')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _busy ? null : _onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        decoration: BoxDecoration(
          color: _busy ? _kPrimary.withValues(alpha: 0.05) : _kSurface,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: _busy ? _kPrimary : _kBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _busy
              ? SizedBox(width: 13, height: 13, child: CircularProgressIndicator(strokeWidth: 1.5, color: _kPrimary))
              : Icon(Icons.near_me_rounded, size: 13, color: _kGreen),
          const SizedBox(width: 5),
          Text(_busy ? 'Buscando...' : 'Cerca de mí',
              style: _ts(12.5, FontWeight.w500, _busy ? _kPrimary : _kText)),
        ]),
      ),
    );
  }
}

class _CiudadItem {
  final String ciudad;
  final int count;
  const _CiudadItem({required this.ciudad, required this.count});
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
          decoration: BoxDecoration(
            color: _kPrimary,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(label,
              style: _ts(13.5, FontWeight.w600, Colors.white)),
        ),
      );
}
