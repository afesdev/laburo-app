import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/ui/features/home/views/feed_tab.dart';
import 'package:oficiosapp/ui/features/home/views/search_tab.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/admin/views/admin_home_screen.dart';
import 'package:oficiosapp/ui/features/favoritos/view_models/favorito_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/features/profesionales/views/map_nearby_screen.dart';
import 'package:oficiosapp/ui/core/widgets/profesional_card.dart';
import 'package:oficiosapp/ui/core/widgets/loading_widget.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/create_publication_screen.dart';
import 'package:oficiosapp/ui/features/promociones/views/crear_promocion_screen.dart';
import 'package:oficiosapp/ui/core/widgets/login_prompt_gradient.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';

// ── Design tokens ─────────────────────────────────────────────────────
const _kPrimary = Color(0xFF4F46E5);
const _kPrimTint = Color(0xFFF5F3FF);
const _kBg = Color(0xFFF8F9FC);
const _kSurface = Color(0xFFFFFFFF);
const _kBorder = Color(0xFFE4E4E7);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

// ─────────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _fabExpanded = false;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;

    // El admin tiene su propio panel
    if (user?.rol == 'admin') return const AdminHomeScreen();

    final esProfesional = user?.profesional != null;
    final mostrarFab = _currentIndex == 0 && esProfesional;

    return Scaffold(
      backgroundColor: _kBg,
      floatingActionButton: mostrarFab
          ? Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_fabExpanded) ...[
                  _FabOption(
                    icon: Icons.campaign_rounded,
                    label: 'Promoción',
                    color: const Color(0xFF7C3AED),
                    onTap: () {
                      _fabExpanded = false;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CrearPromocionScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  _FabOption(
                    icon: Icons.add_rounded,
                    label: 'Publicar',
                    color: _kPrimary,
                    onTap: () {
                      _fabExpanded = false;
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CreatePublicationScreen(
                            profesionalId: user!.profesional!.id,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
                FloatingActionButton(
                  onPressed: () => setState(() => _fabExpanded = !_fabExpanded),
                  backgroundColor: _fabExpanded ? const Color(0xFFDC2626) : _kPrimary,
                  foregroundColor: Colors.white,
                  elevation: 4,
                  shape: const CircleBorder(),
                  child: AnimatedRotation(
                    turns: _fabExpanded ? 0.125 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.add_rounded, size: 28),
                  ),
                ),
              ],
            )
          : null,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const FeedTab(),
          const SearchTab(),
          const _MapTab(),
          _FavoritosBody(),
        ],
      ),
      bottomNavigationBar: _BottomNav(
        currentIndex: _currentIndex,
        onTap: (i) => setState(() => _currentIndex = i),
      ),
    );
  }
}

// ── Bottom Navigation ─────────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.currentIndex, required this.onTap});
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _items = [
    _NavItem(
      icon: Icons.grid_view_rounded,
      iconActive: Icons.grid_view_rounded,
      label: 'Inicio',
    ),
    _NavItem(
      icon: Icons.search_rounded,
      iconActive: Icons.search_rounded,
      label: 'Explorar',
    ),
    _NavItem(
      icon: Icons.map_outlined,
      iconActive: Icons.map_rounded,
      label: 'Mapa',
    ),
    _NavItem(
      icon: Icons.favorite_outline_rounded,
      iconActive: Icons.favorite_rounded,
      label: 'Favoritos',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _kSurface,
        border: const Border(top: BorderSide(color: _kBorder, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: List.generate(_items.length, (i) {
              final item = _items[i];
              final active = i == currentIndex;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? _kPrimary.withValues(alpha: 0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          active ? item.iconActive : item.icon,
                          size: 22,
                          color: active ? _kPrimary : _kMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.label,
                        style: _ts(
                          11,
                          active ? FontWeight.w700 : FontWeight.w400,
                          active ? _kPrimary : _kMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _FabOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _FabOption({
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Colors.white),
            const SizedBox(width: 8),
            Text(label, style: _ts(13, FontWeight.w700, Colors.white)),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData iconActive;
  final String label;
  const _NavItem({
    required this.icon,
    required this.iconActive,
    required this.label,
  });
}

// ── Favoritos Body ────────────────────────────────────────────────────
class _FavoritosBody extends StatefulWidget {
  @override
  State<_FavoritosBody> createState() => _FavoritosBodyState();
}

class _FavoritosBodyState extends State<_FavoritosBody> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthViewModel>().user;
      if (user != null) context.read<FavoritoViewModel>().load(user.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    if (user == null) {
      return const LoginPromptGradient(
        icon: Icons.favorite_outline_rounded,
        title: 'Acceso requerido',
        subtitle: 'Inicia sesión para guardar tus\nprofesionales favoritos',
      );
    }

    return Consumer<FavoritoViewModel>(
      builder: (context, vm, _) {
        if (vm.loading) return const LoadingWidget();

        return RefreshIndicator(
          color: _kPrimary,
          onRefresh: () => vm.load(user.id),
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(22, 32, 22, 0),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Favoritos',
                            style: _ts(26, FontWeight.w800, _kText),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            vm.items.isEmpty
                                ? 'Ningún profesional guardado'
                                : '${vm.items.length} profesional${vm.items.length == 1 ? '' : 'es'} guardados',
                            style: _ts(13.5, FontWeight.w400, _kMuted),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              if (vm.items.isEmpty)
                SliverFillRemaining(child: _FavoritosEmpty())
              else
                SliverPadding(
                  padding: const EdgeInsets.only(top: 16, bottom: 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, i) => ProfesionalCard(
                        profesional: vm.items[i],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProfesionalDetailScreen(
                              profesionalId: vm.items[i].id,
                            ),
                          ),
                        ),
                      ),
                      childCount: vm.items.length,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

// ── Map Tab ───────────────────────────────────────────────────────────
class _MapTab extends StatefulWidget {
  const _MapTab();

  @override
  State<_MapTab> createState() => _MapTabState();
}

class _MapTabState extends State<_MapTab> {
  _Status _status = _Status.loading;
  double? _lat;
  double? _lng;

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    setState(() => _status = _Status.loading);
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        setState(() => _status = _Status.denied);
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      setState(() {
        _lat    = pos.latitude;
        _lng    = pos.longitude;
        _status = _Status.ready;
      });
    } catch (_) {
      // Fallback a Bogotá
      setState(() {
        _lat    = 4.711;
        _lng    = -74.0721;
        _status = _Status.ready;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_status == _Status.loading) {
      return const Scaffold(
        backgroundColor: _kBg,
        body: Center(child: LoadingWidget()),
      );
    }

    if (_status == _Status.denied) {
      return Scaffold(
        backgroundColor: _kBg,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: _kPrimTint,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.location_off_rounded, size: 38, color: _kPrimary),
                ),
                const SizedBox(height: 20),
                Text('Ubicación desactivada', style: _ts(17, FontWeight.w700, _kText)),
                const SizedBox(height: 8),
                Text(
                  'Activa los permisos de ubicación\npara ver profesionales cercanos.',
                  textAlign: TextAlign.center,
                  style: _ts(14, FontWeight.w400, _kMuted).copyWith(height: 1.5),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _fetchLocation,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reintentar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _kPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final repo = context.read<ProfesionalRepository>();
    return MapNearbyScreen(repo: repo, lat: _lat!, lng: _lng!);
  }
}

enum _Status { loading, denied, ready }

class _FavoritosEmpty extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: _kPrimTint,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.favorite_outline_rounded,
                size: 38,
                color: _kPrimary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Todavía sin favoritos',
              style: _ts(17, FontWeight.w700, _kText),
            ),
            const SizedBox(height: 8),
            Text(
              'Guarda profesionales que te gusten\npara encontrarlos fácilmente',
              textAlign: TextAlign.center,
              style: _ts(14, FontWeight.w400, _kMuted).copyWith(height: 1.55),
            ),
          ],
        ),
      ),
    );
  }
}
