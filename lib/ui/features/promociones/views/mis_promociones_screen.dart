import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/data/repositories/promocion_repository.dart';
import 'package:oficiosapp/ui/features/promociones/view_models/mis_promociones_view_model.dart';
import 'package:oficiosapp/ui/features/promociones/views/crear_promocion_screen.dart';
import 'registrar_pago_sheet.dart';

// ── Colores ──────────────────────────────────────────────────────────────────
const _kPrimary = Color(0xFF4F46E5);
const _kAccent = Color(0xFF7C3AED);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kBg = Color(0xFFF8F8FF);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

// ── Colores de estado ─────────────────────────────────────────────────────────
class _EstadoStyle {
  final Color color;
  final Color bg;
  final IconData icon;
  const _EstadoStyle(this.color, this.bg, this.icon);
}

const _estadoStyles = <String, _EstadoStyle>{
  'pendiente_pago': _EstadoStyle(
    Color(0xFFF59E0B),
    Color(0xFFFFFBEB),
    Icons.payment_rounded,
  ),
  'pendiente_aprobacion': _EstadoStyle(
    Color(0xFF3B82F6),
    Color(0xFFEFF6FF),
    Icons.hourglass_top_rounded,
  ),
  'activa': _EstadoStyle(
    Color(0xFF16A34A),
    Color(0xFFF0FDF4),
    Icons.check_circle_rounded,
  ),
  'rechazada': _EstadoStyle(
    Color(0xFFDC2626),
    Color(0xFFFEF2F2),
    Icons.cancel_rounded,
  ),
  'cancelada': _EstadoStyle(
    Color(0xFF6B7280),
    Color(0xFFF3F4F6),
    Icons.remove_circle_rounded,
  ),
  'finalizada': _EstadoStyle(
    Color(0xFF6B7280),
    Color(0xFFF3F4F6),
    Icons.flag_rounded,
  ),
};

// ── Pantalla principal ────────────────────────────────────────────────────────
class MisPromocionesScreen extends StatefulWidget {
  const MisPromocionesScreen({super.key});

  @override
  State<MisPromocionesScreen> createState() => _MisPromocionesScreenState();
}

class _MisPromocionesScreenState extends State<MisPromocionesScreen> {
  late final MisPromocionesViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = MisPromocionesViewModel(context.read<PromocionRepository>());
    _vm.addListener(_onVmChange);
    _vm.load();
  }

  @override
  void dispose() {
    _vm.removeListener(_onVmChange);
    _vm.dispose();
    super.dispose();
  }

  void _onVmChange() {
    if (!mounted) return;
    if (_vm.successMsg != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_vm.successMsg!),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _vm.clearMessages();
    } else if (_vm.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_vm.error!),
          backgroundColor: const Color(0xFFDC2626),
          behavior: SnackBarBehavior.floating,
        ),
      );
      _vm.clearMessages();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: _kBg,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: const BackButton(color: _kText),
          title: Text(
            'Mis Promociones',
            style: _ts(18, FontWeight.w700, _kText),
          ),
          centerTitle: false,
          actions: const [],
        ),
        body: Consumer<MisPromocionesViewModel>(
          builder: (_, vm, _) {
            if (vm.loading && vm.items.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(color: _kPrimary),
              );
            }
            if (vm.items.isEmpty) return _emptyState();
            return RefreshIndicator(
              color: _kPrimary,
              onRefresh: vm.load,
              child: ListView.builder(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
                itemCount: vm.items.length,
                itemBuilder: (_, i) => _PromoCard(promo: vm.items[i], vm: vm),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _irACrear,
          backgroundColor: _kPrimary,
          icon: const Icon(Icons.add_rounded, color: Colors.white),
          label: Text(
            'Nueva Promoción',
            style: _ts(13, FontWeight.w700, Colors.white),
          ),
        ),
      ),
    );
  }

  Future<void> _irACrear() async {
    final creada = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CrearPromocionScreen()),
    );
    if (creada == true) _vm.load();
  }

  Widget _emptyState() => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [_kPrimary, _kAccent]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: const Icon(
            Icons.campaign_rounded,
            color: Colors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 20),
        Text('Sin promociones aún', style: _ts(18, FontWeight.w700, _kText)),
        const SizedBox(height: 8),
        Text(
          'Crea tu primera promoción para\ndestacarte en la app.',
          style: _ts(14, FontWeight.w400, _kMuted),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

// ── Tarjeta de promoción ──────────────────────────────────────────────────────
class _PromoCard extends StatelessWidget {
  final Promocion promo;
  final MisPromocionesViewModel vm;
  const _PromoCard({required this.promo, required this.vm});

  @override
  Widget build(BuildContext context) {
    final style =
        _estadoStyles[promo.estado] ??
        const _EstadoStyle(
          Color(0xFF6B7280),
          Color(0xFFF3F4F6),
          Icons.info_rounded,
        );

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            height: 4,
            decoration: BoxDecoration(
              color: style.color,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Tipo + Estado
                Row(
                  children: [
                    _TipoBadge(tipo: promo.tipo),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: style.bg,
                        borderRadius: BorderRadius.circular(99),
                        border: Border.all(
                          color: style.color.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(style.icon, size: 12, color: style.color),
                          const SizedBox(width: 4),
                          Text(
                            promo.estadoLabel,
                            style: _ts(11, FontWeight.w700, style.color),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '#${promo.id}',
                      style: _ts(12, FontWeight.w500, _kMuted),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Plan
                Row(
                  children: [
                    const Icon(
                      Icons.workspace_premium_rounded,
                      size: 16,
                      color: _kPrimary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      promo.plan.nombre,
                      style: _ts(14, FontWeight.w700, _kText),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      promo.plan.precioFormateado,
                      style: _ts(13, FontWeight.w600, _kPrimary),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Duración / Fecha fin
                Row(
                  children: [
                    const Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: _kMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${promo.plan.duracionDias} días',
                      style: _ts(12, FontWeight.w500, _kMuted),
                    ),
                    if (promo.fechaFin != null) ...[
                      const SizedBox(width: 6),
                      Text('·', style: _ts(12, FontWeight.w500, _kMuted)),
                      const SizedBox(width: 6),
                      Text(
                        'Vence ${_formatFecha(promo.fechaFin!)}',
                        style: _ts(12, FontWeight.w500, _kMuted),
                      ),
                    ],
                  ],
                ),

                // Stats (activa o finalizada)
                if (promo.estaActiva || promo.estado == 'finalizada') ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: _kBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        _Stat(
                          icon: Icons.remove_red_eye_outlined,
                          label: 'Vistas',
                          value: '${promo.impresiones}',
                        ),
                        const SizedBox(width: 20),
                        _Stat(
                          icon: Icons.touch_app_rounded,
                          label: 'Clics',
                          value: '${promo.clics}',
                        ),
                        if (promo.impresiones > 0) ...[
                          const SizedBox(width: 20),
                          _Stat(
                            icon: Icons.percent_rounded,
                            label: 'CTR',
                            value:
                                '${(promo.clics / promo.impresiones * 100).toStringAsFixed(1)}%',
                          ),
                        ],
                      ],
                    ),
                  ),
                ],

                // Botones de acción
                if (promo.puedeCancelar || promo.puedeRegistrarPago) ...[
                  const SizedBox(height: 14),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (promo.puedeRegistrarPago)
                        Expanded(
                          child: _ActionBtn(
                            label: 'Registrar pago',
                            icon: Icons.payment_rounded,
                            color: _kPrimary,
                            onTap: () => _mostrarPago(context),
                          ),
                        ),
                      if (promo.puedeRegistrarPago && promo.puedeCancelar)
                        const SizedBox(width: 10),
                      if (promo.puedeCancelar)
                        Expanded(
                          child: _ActionBtn(
                            label: 'Cancelar',
                            icon: Icons.close_rounded,
                            color: const Color(0xFFDC2626),
                            outlined: true,
                            onTap: () => _confirmarCancelar(context),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarPago(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RegistrarPagoSheet(promo: promo, vm: vm),
    );
  }

  void _confirmarCancelar(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          '¿Cancelar promoción?',
          style: _ts(16, FontWeight.w700, _kText),
        ),
        content: Text(
          'Esta acción no se puede deshacer. Si ya realizaste el pago, contáctanos.',
          style: _ts(14, FontWeight.w400, _kMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('No', style: _ts(14, FontWeight.w600, _kMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              Navigator.pop(context);
              await vm.cancelar(promo.id);
            },
            child: Text(
              'Sí, cancelar',
              style: _ts(13, FontWeight.w700, Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  String _formatFecha(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────
class _TipoBadge extends StatelessWidget {
  final String tipo;
  const _TipoBadge({required this.tipo});

  @override
  Widget build(BuildContext context) {
    final IconData icon;
    final String label;
    switch (tipo) {
      case 'banner':
        icon = Icons.image_rounded;
        label = 'Banner';
      case 'perfil':
        icon = Icons.person_rounded;
        label = 'Perfil';
      default:
        icon = Icons.photo_library_rounded;
        label = 'Publicación';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_kPrimary, _kAccent]),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: Colors.white),
          const SizedBox(width: 4),
          Text(label, style: _ts(10, FontWeight.w700, Colors.white)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _Stat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 14, color: _kMuted),
      const SizedBox(width: 4),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: _ts(13, FontWeight.w700, _kText)),
          Text(label, style: _ts(10, FontWeight.w500, _kMuted)),
        ],
      ),
    ],
  );
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool outlined;
  final VoidCallback onTap;
  const _ActionBtn({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : color,
        border: outlined ? Border.all(color: color) : null,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 15, color: outlined ? color : Colors.white),
          const SizedBox(width: 6),
          Text(
            label,
            style: _ts(13, FontWeight.w700, outlined ? color : Colors.white),
          ),
        ],
      ),
    ),
  );
}
