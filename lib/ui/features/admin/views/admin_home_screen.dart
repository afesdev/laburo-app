import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/repositories/verificacion_repository.dart';
import 'package:oficiosapp/data/repositories/denuncia_repository.dart';
import 'package:oficiosapp/data/repositories/promocion_repository.dart';
import 'package:oficiosapp/data/repositories/usuario_repository.dart';
import 'package:oficiosapp/ui/features/admin/views/admin_denuncias_screen.dart';
import 'package:oficiosapp/ui/features/admin/views/admin_usuarios_screen.dart';
import 'package:oficiosapp/ui/features/admin/views/admin_promociones_screen.dart';
import 'package:oficiosapp/ui/features/verificacion/views/admin_verificaciones_screen.dart';
import 'package:oficiosapp/ui/features/perfil/views/perfil_screen.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kBg = Color(0xFFF8F9FC);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kBorder = Color(0xFFE4E4E7);
const _kGreen = Color(0xFF10B981);
const _kRed = Color(0xFFEF4444);
const _kAmber = Color(0xFFF59E0B);
const _kPurple = Color(0xFF7C3AED);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      body: IndexedStack(
        index: _tab,
        children: const [
          _AdminPanel(),
          PerfilScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: _kBorder)),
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
              children: [
                _NavItem(
                  icon: Icons.admin_panel_settings_outlined,
                  iconActive: Icons.admin_panel_settings_rounded,
                  label: 'Panel',
                  active: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                _NavItem(
                  icon: Icons.person_outline_rounded,
                  iconActive: Icons.person_rounded,
                  label: 'Mi perfil',
                  active: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData iconActive;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.iconActive,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
              decoration: BoxDecoration(
                color: active ? _kPrimary.withValues(alpha: 0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(active ? iconActive : icon,
                  size: 22, color: active ? _kPrimary : _kMuted),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: _ts(11, active ? FontWeight.w700 : FontWeight.w400,
                    active ? _kPrimary : _kMuted)),
          ],
        ),
      ),
    );
  }
}

// ── Panel principal ────────────────────────────────────────────────────────────

class _AdminPanel extends StatefulWidget {
  const _AdminPanel();

  @override
  State<_AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<_AdminPanel> {
  int? _verificacionesPendientes;
  int? _denunciasPendientes;
  int? _promocionesPendientes;
  int? _totalUsuarios;
  bool _loadingStats = true;

  @override
  void initState() {
    super.initState();
    _cargarStats();
  }

  Future<void> _cargarStats() async {
    setState(() => _loadingStats = true);
    try {
      final results = await Future.wait([
        context.read<VerificacionRepository>().pendientes().then((l) => l.length),
        context.read<DenunciaRepository>().listar().then((l) => l.where((d) => d.esPendiente).length),
        context.read<PromocionRepository>().getAll(estado: 'pendiente_aprobacion').then((l) => l.length),
        context.read<UsuarioRepository>().listar().then((l) => l.length),
      ]);
      if (mounted) {
        setState(() {
          _verificacionesPendientes = results[0];
          _denunciasPendientes = results[1];
          _promocionesPendientes = results[2];
          _totalUsuarios = results[3];
          _loadingStats = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingStats = false);
    }
  }

  void _push(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
        .then((_) => _cargarStats());
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _cargarStats,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44, height: 44,
                          decoration: BoxDecoration(
                            color: _kPrimary,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.admin_panel_settings_rounded,
                              color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Panel de administración',
                                style: _ts(20, FontWeight.w800, _kText)),
                            Text('OficiosApp', style: _ts(13, FontWeight.w400, _kMuted)),
                          ],
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.refresh_rounded, color: _kMuted),
                          onPressed: _cargarStats,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Text('Gestión', style: _ts(13, FontWeight.w600, _kMuted)),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                delegate: SliverChildListDelegate([
                  _AdminCard(
                    icon: Icons.verified_user_rounded,
                    label: 'Verificaciones',
                    subtitle: _loadingStats ? '...' : '${_verificacionesPendientes ?? 0} pendientes',
                    color: _kPrimary,
                    badge: _verificacionesPendientes,
                    onTap: () => _push(const AdminVerificacionesScreen()),
                  ),
                  _AdminCard(
                    icon: Icons.report_rounded,
                    label: 'Denuncias',
                    subtitle: _loadingStats ? '...' : '${_denunciasPendientes ?? 0} pendientes',
                    color: _kRed,
                    badge: _denunciasPendientes,
                    onTap: () => _push(const AdminDenunciasScreen()),
                  ),
                  _AdminCard(
                    icon: Icons.campaign_rounded,
                    label: 'Promociones',
                    subtitle: _loadingStats ? '...' : '${_promocionesPendientes ?? 0} por aprobar',
                    color: _kPurple,
                    badge: _promocionesPendientes,
                    onTap: () => _push(const AdminPromocionesScreen()),
                  ),
                  _AdminCard(
                    icon: Icons.people_rounded,
                    label: 'Usuarios',
                    subtitle: _loadingStats ? '...' : '${_totalUsuarios ?? 0} registrados',
                    color: _kGreen,
                    badge: null,
                    onTap: () => _push(const AdminUsuariosScreen()),
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final int? badge;
  final VoidCallback onTap;

  const _AdminCard({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const Spacer(),
                if (badge != null && badge! > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$badge',
                        style: _ts(11, FontWeight.w700, Colors.white)),
                  ),
              ],
            ),
            const Spacer(),
            Text(label, style: _ts(15, FontWeight.w700, _kText)),
            const SizedBox(height: 4),
            Text(subtitle, style: _ts(12, FontWeight.w400, _kMuted)),
            const SizedBox(height: 4),
            Row(
              children: [
                const Spacer(),
                Icon(Icons.arrow_forward_rounded, size: 16, color: color),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
