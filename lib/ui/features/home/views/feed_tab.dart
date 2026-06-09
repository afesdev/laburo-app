import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/models/categoria.dart';
import 'package:oficiosapp/ui/core/utils/categoria_icons.dart';
import 'package:oficiosapp/ui/features/home/view_models/home_view_model.dart';
import 'package:oficiosapp/ui/features/home/view_models/publicacione_feed_view_model.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_list_screen.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/core/widgets/publicacion_card.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/publicaciones_by_category_screen.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/publicacione_detail_screen.dart';
import 'package:oficiosapp/ui/features/perfil/views/perfil_screen.dart';
import 'package:oficiosapp/ui/features/auth/views/login_screen.dart';
import 'package:oficiosapp/ui/features/promociones/view_models/promocion_view_model.dart';
import 'package:oficiosapp/ui/features/promociones/widgets/promociones_carrusel.dart';
import 'package:oficiosapp/ui/features/promociones/widgets/promocion_feed_item.dart';

// ── Design tokens ──────────────────────────────────────────────────────────────
const _cPrimary  = Color(0xFF4F46E5);
const _cPrimTint = Color(0xFFF5F3FF);
const _cAccent   = Color(0xFF7C3AED);
const _cSurf     = Color(0xFFFFFFFF);
const _cBg       = Color(0xFFF8F9FC);
const _cBord     = Color(0xFFE4E4E7);
const _cText     = Color(0xFF18181B);
const _cSub      = Color(0xFF71717A);

TextStyle _t(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

// ── FeedTab ────────────────────────────────────────────────────────────────────
class FeedTab extends StatefulWidget {
  const FeedTab({super.key});
  @override
  State<FeedTab> createState() => _FeedTabState();
}

class _FeedTabState extends State<FeedTab> {
  final _scrollCtrl  = ScrollController();
  final _searchCtrl  = TextEditingController();
  final _searchFocus = FocusNode();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HomeViewModel>().load();
      context.read<PublicacioneFeedViewModel>().load();
      context.read<PromocionViewModel>().load();
    });
    _scrollCtrl.addListener(_onScroll);
    _searchFocus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onSearchChanged(String v) {
    final q = v.trim();
    setState(() => _searchQuery = q);
    if (q.length >= 2) {
      context.read<PublicacioneFeedViewModel>().load(q: q);
    } else if (q.isEmpty) {
      context.read<PublicacioneFeedViewModel>().load();
    }
  }

  void _clearSearch() {
    _searchCtrl.clear();
    _searchFocus.unfocus();
    setState(() => _searchQuery = '');
    context.read<PublicacioneFeedViewModel>().load();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 300) {
      context.read<PublicacioneFeedViewModel>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PublicacioneFeedViewModel, HomeViewModel>(
      builder: (context, feedVm, homeVm, _) {
        final isSearching = _searchQuery.length >= 2;

        return RefreshIndicator(
          color: _cPrimary,
          onRefresh: () async {
            await Future.wait([
              feedVm.load(),
              homeVm.load(),
              context.read<PromocionViewModel>().load(),
            ]);
          },
          child: CustomScrollView(
            controller: _scrollCtrl,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [

              // ── Hero ────────────────────────────────────────────────────
              SliverToBoxAdapter(child: _HeroSection(
                searchCtrl: _searchCtrl,
                searchFocus: _searchFocus,
                searchQuery: _searchQuery,
                onSearchChanged: _onSearchChanged,
                onClearSearch: _clearSearch,
              )),

              if (isSearching) ...[
                // ── Resultados ───────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Resultados para "$_searchQuery"',
                            style: _t(16, FontWeight.w700, _cText),
                          ),
                        ),
                        GestureDetector(
                          onTap: _clearSearch,
                          child: Text('Limpiar', style: _t(13, FontWeight.w600, _cPrimary)),
                        ),
                      ],
                    ),
                  ),
                ),
                if (feedVm.loading)
                  SliverList(delegate: SliverChildBuilderDelegate(
                    (_, __) => const _SkeletonCard(), childCount: 3))
                else if (feedVm.items.isEmpty)
                  const SliverToBoxAdapter(child: _EmptySearch())
                else ...[
                  SliverList(delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final pub = feedVm.items[i];
                      return PublicacionCard(
                        pub: pub,
                        onTap: () => Navigator.push(ctx, MaterialPageRoute(
                          builder: (_) => PublicacioneDetailScreen(
                            publicacioneId: pub.id, initialData: pub),
                        )),
                        onProfileTap: () => Navigator.push(ctx, MaterialPageRoute(
                          builder: (_) => ProfesionalDetailScreen(
                            profesionalId: pub.profesionalId),
                        )),
                      );
                    },
                    childCount: feedVm.items.length,
                  )),
                  if (feedVm.loadingMore)
                    const SliverToBoxAdapter(child: _LoadingMore()),
                ],
              ] else ...[

                // ── Categorías ───────────────────────────────────────────
                SliverToBoxAdapter(child: _CategoriasSection(vm: homeVm)),

                // ── Banners patrocinados ─────────────────────────────────
                const SliverToBoxAdapter(child: PromocionesCarrusel()),

                // ── Perfiles destacados ──────────────────────────────────
                const SliverToBoxAdapter(child: _PerfilesDestacadosSection()),

                // ── Sección publicaciones ────────────────────────────────
                SliverToBoxAdapter(child: _SectionHeader(
                  title: 'Publicaciones recientes',
                  icon: Icons.auto_awesome_rounded,
                )),

                if (feedVm.loading)
                  SliverList(delegate: SliverChildBuilderDelegate(
                    (_, __) => const _SkeletonCard(), childCount: 3))
                else if (feedVm.error != null)
                  SliverToBoxAdapter(child: _ErrorState(
                    error: feedVm.error!, onRetry: feedVm.load))
                else if (feedVm.items.isEmpty)
                  const SliverToBoxAdapter(child: _EmptyState())
                else ...[
                  _MixedFeedSliver(feedVm: feedVm),
                  if (feedVm.loadingMore)
                    const SliverToBoxAdapter(child: _LoadingMore()),
                ],
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        );
      },
    );
  }
}

// ── Hero Section ───────────────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  final TextEditingController searchCtrl;
  final FocusNode searchFocus;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  const _HeroSection({
    required this.searchCtrl,
    required this.searchFocus,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthViewModel>().user;
    final firstName = user?.nombreCompleto.split(' ').first ?? '';
    final avatarUrl = user?.profesional?.fotoPerfilUrl ?? user?.fotoPerfilUrl;
    final hour = DateTime.now().hour;
    final greeting = hour < 12 ? 'Buenos días' : hour < 18 ? 'Buenas tardes' : 'Buenas noches';

    return Container(
      color: _cSurf,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top strip gradiente
          Container(
            height: 3,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [_cPrimary, _cAccent, Color(0xFF06B6D4)],
              ),
            ),
          ),

          // Cabecera
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                // Logo + saludo
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nombre app
                      Row(
                        children: [
                          Container(
                            width: 32, height: 32,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6366F1), Color(0xFF4338CA)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.handyman_rounded,
                                color: Colors.white, size: 17),
                          ),
                          const SizedBox(width: 9),
                          ShaderMask(
                            shaderCallback: (b) => const LinearGradient(
                              colors: [_cPrimary, _cAccent],
                            ).createShader(b),
                            child: Text('Laburo',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      // Saludo
                      if (user != null)
                        Text('$greeting, $firstName 👋',
                            style: _t(13, FontWeight.w500, _cSub))
                      else
                        Text('Encuentra el profesional ideal',
                            style: _t(13, FontWeight.w500, _cSub)),
                    ],
                  ),
                ),

                // Avatar / Login
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => user != null
                        ? const PerfilScreen()
                        : const LoginScreen(),
                  )),
                  child: user != null
                      ? _Avatar(avatarUrl: avatarUrl, nombre: user.nombreCompleto)
                      : _LoginButton(),
                ),
              ],
            ),
          ),

          // Barra de búsqueda
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 50,
              decoration: BoxDecoration(
                color: _cBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: searchFocus.hasFocus ? _cPrimary : _cBord,
                  width: searchFocus.hasFocus ? 1.5 : 1,
                ),
                boxShadow: searchFocus.hasFocus ? [
                  BoxShadow(
                    color: _cPrimary.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ] : [],
              ),
              child: TextField(
                controller: searchCtrl,
                focusNode: searchFocus,
                onChanged: onSearchChanged,
                style: _t(14, FontWeight.w500, _cText),
                decoration: InputDecoration(
                  hintText: 'Buscar oficio, profesional...',
                  hintStyle: _t(14, FontWeight.w400, _cSub),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(left: 14, right: 8),
                    child: Icon(Icons.search_rounded,
                        size: 20,
                        color: searchFocus.hasFocus ? _cPrimary : _cSub),
                  ),
                  prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Container(
                            width: 20, height: 20,
                            decoration: BoxDecoration(
                              color: _cSub.withValues(alpha: 0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded,
                                size: 12, color: _cSub),
                          ),
                          onPressed: onClearSearch,
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),

          // Separador inferior
          Container(height: 1, color: _cBord),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String? avatarUrl;
  final String nombre;
  const _Avatar({required this.avatarUrl, required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42, height: 42,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: _cPrimary.withValues(alpha: 0.3), width: 2),
        color: _cPrimTint,
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null
          ? CachedNetworkImage(imageUrl: avatarUrl!, fit: BoxFit.cover,
              placeholder: (_, _) => _initial(nombre),
              errorWidget: (_, _, _) => _initial(nombre))
          : _initial(nombre),
    );
  }

  Widget _initial(String n) => Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [_cPrimary, _cAccent],
        begin: Alignment.topLeft, end: Alignment.bottomRight,
      ),
    ),
    child: Center(
      child: Text(
        n.isNotEmpty ? n[0].toUpperCase() : '?',
        style: GoogleFonts.plusJakartaSans(
          fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
      ),
    ),
  );
}

class _LoginButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_cPrimary, _cAccent]),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text('Entrar', style: _t(13, FontWeight.w700, Colors.white)),
    );
  }
}

// ── Categorías ────────────────────────────────────────────────────────────────
class _CategoriasSection extends StatelessWidget {
  final HomeViewModel vm;
  const _CategoriasSection({required this.vm});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: _cSurf,
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('¿Qué necesitas hoy?',
                    style: _t(16, FontWeight.w700, _cText)),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(
                    builder: (_) => const ProfesionalListScreen())),
                  child: Row(
                    children: [
                      Text('Ver todos', style: _t(13, FontWeight.w600, _cPrimary)),
                      const SizedBox(width: 2),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          size: 11, color: _cPrimary),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 100,
            child: vm.loading
                ? _skeletonCats()
                : vm.categorias.isEmpty
                    ? const SizedBox.shrink()
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: vm.categorias.length,
                        itemBuilder: (ctx, i) =>
                            _CategoryChip(categoria: vm.categorias[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _skeletonCats() => ListView.builder(
    scrollDirection: Axis.horizontal,
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.symmetric(horizontal: 20),
    itemCount: 6,
    itemBuilder: (_, __) => Container(
      width: 72, margin: const EdgeInsets.only(right: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(width: 58, height: 58,
              decoration: BoxDecoration(
                color: _cBord, borderRadius: BorderRadius.circular(18))),
          const SizedBox(height: 8),
          Container(width: 48, height: 10,
              decoration: BoxDecoration(
                color: _cBord, borderRadius: BorderRadius.circular(5))),
        ],
      ),
    ),
  );
}

class _CategoryChip extends StatelessWidget {
  final Categoria categoria;
  const _CategoryChip({required this.categoria});

  @override
  Widget build(BuildContext context) {
    final color = CategoriaIcons.getColor(categoria.nombre);
    final icon  = CategoriaIcons.getIcon(categoria.nombre);

    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(
        builder: (_) => PublicacionesByCategoryScreen(categoria: categoria))),
      child: Container(
        width: 72,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 58, height: 58,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: color.withValues(alpha: 0.2), width: 1.5),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(height: 7),
            Text(
              categoria.nombre,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: _t(10, FontWeight.w600, _cText),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Perfiles destacados (horizontal) ──────────────────────────────────────────
class _PerfilesDestacadosSection extends StatelessWidget {
  const _PerfilesDestacadosSection();

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PromocionViewModel>();
    final perfiles = vm.feedItems.where((p) => p.esPerfil).toList();

    if (vm.loading) return _skeleton();
    if (perfiles.isEmpty) return const SizedBox.shrink();

    return Container(
      color: _cSurf,
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
            child: Row(
              children: [
                Container(
                  width: 28, height: 28,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.workspace_premium_rounded,
                      size: 16, color: Color(0xFFF59E0B)),
                ),
                const SizedBox(width: 10),
                Text('Profesionales destacados',
                    style: _t(16, FontWeight.w700, _cText)),
              ],
            ),
          ),
          SizedBox(
            height: 168,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: perfiles.length,
              itemBuilder: (ctx, i) => _PerfilChip(promo: perfiles[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeleton() => Container(
    color: _cSurf,
    padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 180, height: 16,
            decoration: BoxDecoration(color: _cBord,
                borderRadius: BorderRadius.circular(8))),
        const SizedBox(height: 14),
        SizedBox(
          height: 168,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 4,
            itemBuilder: (_, __) => Container(
              width: 120, height: 168,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: _cBord, borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    ),
  );
}

class _PerfilChip extends StatelessWidget {
  final dynamic promo;
  const _PerfilChip({required this.promo});

  @override
  Widget build(BuildContext context) {
    final prof = promo.profesional;
    final categoria = prof?.categoria?.nombre ?? '';
    final color = categoria.isNotEmpty
        ? CategoriaIcons.getColor(categoria)
        : _cPrimary;
    final icon = CategoriaIcons.getIcon(categoria);
    final nombre = prof?.usuario?.nombreCompleto ?? '';

    return GestureDetector(
      onTap: () {
        final profId = prof?.id;
        if (profId == null) return;
        context.read<PromocionViewModel>().registrarClic(promo.id);
        Navigator.push(context, MaterialPageRoute(
          builder: (_) => ProfesionalDetailScreen(profesionalId: profId)));
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: _cSurf,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _cBord),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          children: [
            // Foto
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Container(
                height: 90, width: double.infinity,
                color: color.withValues(alpha: 0.1),
                child: prof?.fotoPerfilUrl != null
                    ? CachedNetworkImage(
                        imageUrl: prof!.fotoPerfilUrl!,
                        fit: BoxFit.cover,
                        placeholder: (_, _) => _iconPlaceholder(icon, color),
                        errorWidget: (_, _, _) => _iconPlaceholder(icon, color),
                      )
                    : _iconPlaceholder(icon, color),
              ),
            ),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nombre,
                      style: _t(11, FontWeight.w700, _cText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      categoria,
                      style: _t(10, FontWeight.w600, color),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('Ver perfil',
                          textAlign: TextAlign.center,
                          style: _t(10, FontWeight.w700, color)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _iconPlaceholder(IconData icon, Color color) => Center(
    child: Icon(icon, size: 36, color: color.withValues(alpha: 0.5)));
}

// ── Section Header ─────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  const _SectionHeader({required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 14),
      child: Row(
        children: [
          Container(
            width: 28, height: 28,
            decoration: BoxDecoration(
              color: _cPrimTint,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 15, color: _cPrimary),
          ),
          const SizedBox(width: 10),
          Text(title, style: _t(16, FontWeight.w700, _cText)),
        ],
      ),
    );
  }
}

// ── Mixed Feed ────────────────────────────────────────────────────────────────
class _MixedFeedSliver extends StatelessWidget {
  final PublicacioneFeedViewModel feedVm;
  static const _kInterval = 4;

  const _MixedFeedSliver({required this.feedVm});

  @override
  Widget build(BuildContext context) {
    final promoVm = context.watch<PromocionViewModel>();
    // Solo publicaciones patrocinadas en el feed (perfiles ya están arriba)
    final promos = promoVm.feedItems.where((p) => p.esPublicacion).toList();
    final pubs   = feedVm.items;

    final List<_FeedEntry> entries = [];
    int promoIdx = 0;

    for (int i = 0; i < pubs.length; i++) {
      entries.add(_FeedEntry.pub(pubs[i]));
      if (promos.isNotEmpty && (i + 1) % _kInterval == 0) {
        entries.add(_FeedEntry.promo(promos[promoIdx % promos.length]));
        promoIdx++;
      }
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (ctx, i) {
          final entry = entries[i];
          if (entry.isPromo) return PromocionFeedItem(promo: entry.promo!);
          final pub = entry.pub!;
          return PublicacionCard(
            pub: pub,
            onTap: () => Navigator.push(ctx, MaterialPageRoute(
              builder: (_) => PublicacioneDetailScreen(
                publicacioneId: pub.id, initialData: pub))),
            onProfileTap: () => Navigator.push(ctx, MaterialPageRoute(
              builder: (_) => ProfesionalDetailScreen(
                profesionalId: pub.profesionalId))),
          );
        },
        childCount: entries.length,
      ),
    );
  }
}

class _FeedEntry {
  final dynamic pub;
  final dynamic promo;
  final bool isPromo;
  const _FeedEntry._({this.pub, this.promo, required this.isPromo});
  factory _FeedEntry.pub(dynamic p) => _FeedEntry._(pub: p, isPromo: false);
  factory _FeedEntry.promo(dynamic p) => _FeedEntry._(promo: p, isPromo: true);
}

// ── Skeletons & Estados ────────────────────────────────────────────────────────
class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      decoration: BoxDecoration(
        color: _cSurf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cBord),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _Shimmer(width: 40, height: 40, radius: 20),
                const SizedBox(width: 10),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Shimmer(width: 130, height: 13, radius: 6),
                  const SizedBox(height: 5),
                  _Shimmer(width: 90, height: 11, radius: 6),
                ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _Shimmer(width: double.infinity, height: 200, radius: 12),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _Shimmer(width: 210, height: 15, radius: 6),
              const SizedBox(height: 7),
              _Shimmer(width: double.infinity, height: 12, radius: 6),
              const SizedBox(height: 5),
              _Shimmer(width: 150, height: 12, radius: 6),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double width, height, radius;
  const _Shimmer({required this.width, required this.height, required this.radius});

  @override
  Widget build(BuildContext context) => Container(
    width: width, height: height,
    decoration: BoxDecoration(
      color: _cBg,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _LoadingMore extends StatelessWidget {
  const _LoadingMore();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 24),
    child: Center(child: CircularProgressIndicator(color: _cPrimary, strokeWidth: 2)),
  );
}

class _EmptySearch extends StatelessWidget {
  const _EmptySearch();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 40),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 72, height: 72,
          decoration: BoxDecoration(color: _cPrimTint, shape: BoxShape.circle),
          child: const Icon(Icons.search_off_rounded, color: _cPrimary, size: 36)),
        const SizedBox(height: 16),
        Text('Sin resultados', style: _t(16, FontWeight.w700, _cText)),
        const SizedBox(height: 6),
        Text('Intenta con otro término', textAlign: TextAlign.center,
            style: _t(13, FontWeight.w400, _cSub)),
      ],
    ),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 40),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 80, height: 80,
          decoration: BoxDecoration(color: _cPrimTint, shape: BoxShape.circle),
          child: const Icon(Icons.photo_library_outlined, color: _cPrimary, size: 40)),
        const SizedBox(height: 16),
        Text('Sin publicaciones aún', style: _t(16, FontWeight.w700, _cText)),
        const SizedBox(height: 6),
        Text('Las publicaciones aparecerán aquí', textAlign: TextAlign.center,
            style: _t(13, FontWeight.w400, _cSub)),
      ],
    ),
  );
}

class _ErrorState extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(40),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 72, height: 72,
          decoration: BoxDecoration(color: _cPrimTint, shape: BoxShape.circle),
          child: const Icon(Icons.error_outline_rounded, color: _cPrimary, size: 36)),
        const SizedBox(height: 16),
        Text('Algo salió mal', style: _t(16, FontWeight.w700, _cText)),
        const SizedBox(height: 8),
        Text(error, textAlign: TextAlign.center,
            style: _t(13, FontWeight.w400, _cSub), maxLines: 3,
            overflow: TextOverflow.ellipsis),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: onRetry,
          style: FilledButton.styleFrom(
            backgroundColor: _cPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text('Reintentar', style: _t(14, FontWeight.w700, Colors.white)),
        ),
      ],
    ),
  );
}
