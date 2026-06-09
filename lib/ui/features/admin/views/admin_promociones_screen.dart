import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/data/repositories/promocion_repository.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kPrimTint = Color(0xFFF5F3FF);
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

class AdminPromocionesScreen extends StatefulWidget {
  const AdminPromocionesScreen({super.key});

  @override
  State<AdminPromocionesScreen> createState() => _AdminPromocionesScreenState();
}

class _AdminPromocionesScreenState extends State<AdminPromocionesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  List<Promocion>? _pendientes;
  List<Promocion>? _todas;
  bool _loadingPend = true;
  bool _loadingTodas = true;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _loadPendientes();
    _loadTodas();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _loadPendientes() async {
    setState(() => _loadingPend = true);
    try {
      final items = await context.read<PromocionRepository>().getAll(estado: 'pendiente_aprobacion');
      if (mounted) setState(() { _pendientes = items; _loadingPend = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingPend = false);
    }
  }

  Future<void> _loadTodas() async {
    setState(() => _loadingTodas = true);
    try {
      final items = await context.read<PromocionRepository>().getAll();
      if (mounted) setState(() { _todas = items; _loadingTodas = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingTodas = false);
    }
  }

  Future<void> _aprobar(Promocion p) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Aprobar promoción', style: _ts(17, FontWeight.w700, _kText)),
        content: Text('¿Confirmas la aprobación de la promoción "${p.plan.nombre}" de ${p.profesional?.usuario?.nombreCompleto ?? "—"}?',
            style: _ts(14, FontWeight.w400, _kMuted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('Cancelar', style: _ts(14, FontWeight.w500, _kMuted))),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: _kGreen),
            child: Text('Aprobar', style: _ts(14, FontWeight.w600, Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<PromocionRepository>().aprobar(p.id);
      _loadPendientes();
      _loadTodas();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _rechazar(Promocion p) async {
    final motivoCtrl = TextEditingController();
    final motivo = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Rechazar promoción', style: _ts(17, FontWeight.w700, _kText)),
        content: TextField(
          controller: motivoCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Motivo del rechazo',
            filled: true,
            fillColor: _kBg,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
              child: Text('Cancelar', style: _ts(14, FontWeight.w500, _kMuted))),
          FilledButton(
            onPressed: () => Navigator.pop(context, motivoCtrl.text),
            style: FilledButton.styleFrom(backgroundColor: _kRed),
            child: Text('Rechazar', style: _ts(14, FontWeight.w600, Colors.white)),
          ),
        ],
      ),
    );
    if (motivo == null) return;
    try {
      await context.read<PromocionRepository>().rechazar(p.id, motivo);
      _loadPendientes();
      _loadTodas();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _kText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Promociones', style: _ts(18, FontWeight.w700, _kText)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: _kMuted),
            onPressed: () { _loadPendientes(); _loadTodas(); },
          ),
        ],
        bottom: TabBar(
          controller: _tab,
          indicatorColor: _kPrimary,
          labelStyle: _ts(14, FontWeight.w600, _kPrimary),
          unselectedLabelStyle: _ts(14, FontWeight.w500, _kMuted),
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Por aprobar'),
                  if (_pendientes != null && _pendientes!.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: _kPurple, borderRadius: BorderRadius.circular(10)),
                      child: Text('${_pendientes!.length}', style: _ts(11, FontWeight.w700, Colors.white)),
                    ),
                  ],
                ],
              ),
            ),
            const Tab(text: 'Todas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          _PromoList(
            loading: _loadingPend,
            items: _pendientes,
            emptyMsg: 'Sin promociones pendientes',
            onRefresh: _loadPendientes,
            onAprobar: _aprobar,
            onRechazar: _rechazar,
          ),
          _PromoList(
            loading: _loadingTodas,
            items: _todas,
            emptyMsg: 'Sin promociones',
            onRefresh: _loadTodas,
          ),
        ],
      ),
    );
  }
}

class _PromoList extends StatelessWidget {
  final bool loading;
  final List<Promocion>? items;
  final String emptyMsg;
  final Future<void> Function() onRefresh;
  final void Function(Promocion)? onAprobar;
  final void Function(Promocion)? onRechazar;

  const _PromoList({
    required this.loading,
    required this.items,
    required this.emptyMsg,
    required this.onRefresh,
    this.onAprobar,
    this.onRechazar,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());
    if (items == null || items!.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(color: _kPrimTint, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.campaign_rounded, size: 32, color: _kPrimary),
            ),
            const SizedBox(height: 16),
            Text(emptyMsg, style: _ts(16, FontWeight.w600, _kText)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items!.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _PromoCard(
          item: items![i],
          onAprobar: onAprobar,
          onRechazar: onRechazar,
        ),
      ),
    );
  }
}

class _PromoCard extends StatelessWidget {
  final Promocion item;
  final void Function(Promocion)? onAprobar;
  final void Function(Promocion)? onRechazar;

  const _PromoCard({required this.item, this.onAprobar, this.onRechazar});

  @override
  Widget build(BuildContext context) {
    final (badgeColor, badgeText) = switch (item.estado) {
      'activa' => (_kGreen, 'Activa'),
      'pendiente_aprobacion' => (_kPurple, 'Por aprobar'),
      'pendiente_pago' => (_kAmber, 'Pend. pago'),
      'rechazada' => (_kRed, 'Rechazada'),
      'finalizada' => (_kMuted, 'Finalizada'),
      _ => (_kMuted, item.estado),
    };

    final monto = item.pagos.isNotEmpty ? item.pagos.first.monto : item.plan.precio;
    final montoFmt = '\$${monto.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')} COP';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _kBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: _kPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.campaign_rounded, color: _kPurple, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.profesional?.usuario?.nombreCompleto ?? '—',
                        style: _ts(14, FontWeight.w600, _kText),
                      ),
                      Text('${item.tipoLabel} · ${item.plan.nombre}',
                          style: _ts(12, FontWeight.w400, _kMuted)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(badgeText, style: _ts(11, FontWeight.w600, badgeColor)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _Row(icon: Icons.payments_rounded, text: montoFmt),
            if (item.pagos.isNotEmpty)
              _Row(icon: Icons.receipt_rounded, text: 'Método: ${item.pagos.first.metodoPago}'),
            if (item.fechaInicio != null)
              _Row(icon: Icons.calendar_month_rounded, text: 'Inicio: ${_fmt(item.fechaInicio!)}'),
            if (item.fechaFin != null)
              _Row(icon: Icons.event_rounded, text: 'Fin: ${_fmt(item.fechaFin!)}'),
            if (onAprobar != null && onRechazar != null && item.estado == 'pendiente_aprobacion') ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => onRechazar!(item),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _kRed,
                        side: const BorderSide(color: _kRed),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      child: Text('Rechazar', style: _ts(13, FontWeight.w600, _kRed)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => onAprobar!(item),
                      style: FilledButton.styleFrom(
                        backgroundColor: _kGreen,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(vertical: 11),
                      ),
                      child: Text('Aprobar', style: _ts(13, FontWeight.w600, Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Row({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      children: [
        Icon(icon, size: 14, color: _kMuted),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: _ts(12, FontWeight.w400, _kMuted))),
      ],
    ),
  );
}
