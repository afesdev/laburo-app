import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/denuncia.dart';
import 'package:oficiosapp/data/repositories/denuncia_repository.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kPrimTint = Color(0xFFF5F3FF);
const _kBg = Color(0xFFF8F9FC);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kBorder = Color(0xFFE4E4E7);
const _kGreen = Color(0xFF10B981);
const _kRed = Color(0xFFEF4444);
const _kAmber = Color(0xFFF59E0B);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

class AdminDenunciasScreen extends StatefulWidget {
  const AdminDenunciasScreen({super.key});

  @override
  State<AdminDenunciasScreen> createState() => _AdminDenunciasScreenState();
}

class _AdminDenunciasScreenState extends State<AdminDenunciasScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tab;
  List<Denuncia>? _todas;
  bool _loading = true;
  String? _error;

  List<Denuncia> get _pendientes => _todas?.where((d) => d.esPendiente).toList() ?? [];
  List<Denuncia> get _historial => _todas?.where((d) => !d.esPendiente).toList() ?? [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final items = await context.read<DenunciaRepository>().listar();
      if (mounted) setState(() { _todas = items; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _resolver(Denuncia d) async {
    final result = await showDialog<_ResolverResult>(
      context: context,
      builder: (_) => _ResolverDialog(denuncia: d),
    );
    if (result == null) return;
    try {
      await context.read<DenunciaRepository>().resolver(
        d.id, result.estado, notasAdmin: result.notas,
      );
      _load();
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
        title: Text('Denuncias', style: _ts(18, FontWeight.w700, _kText)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded, color: _kMuted), onPressed: _load),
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
                  const Text('Pendientes'),
                  if (_pendientes.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: _kAmber, borderRadius: BorderRadius.circular(10)),
                      child: Text('${_pendientes.length}', style: _ts(11, FontWeight.w700, Colors.white)),
                    ),
                  ],
                ],
              ),
            ),
            const Tab(text: 'Historial'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _ErrorView(error: _error!, onRetry: _load)
              : TabBarView(
                  controller: _tab,
                  children: [
                    _DenunciaList(
                      items: _pendientes,
                      emptyMsg: 'Sin denuncias pendientes',
                      onRefresh: _load,
                      onResolver: _resolver,
                    ),
                    _DenunciaList(
                      items: _historial,
                      emptyMsg: 'Sin historial de denuncias',
                      onRefresh: _load,
                    ),
                  ],
                ),
    );
  }
}

class _DenunciaList extends StatelessWidget {
  final List<Denuncia> items;
  final String emptyMsg;
  final Future<void> Function() onRefresh;
  final void Function(Denuncia)? onResolver;

  const _DenunciaList({
    required this.items,
    required this.emptyMsg,
    required this.onRefresh,
    this.onResolver,
  });

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(color: _kPrimTint, borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.report_off_rounded, size: 32, color: _kPrimary),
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
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _DenunciaCard(item: items[i], onResolver: onResolver),
      ),
    );
  }
}

class _DenunciaCard extends StatelessWidget {
  final Denuncia item;
  final void Function(Denuncia)? onResolver;

  const _DenunciaCard({required this.item, this.onResolver});

  @override
  Widget build(BuildContext context) {
    final (badgeColor, badgeText) = item.esPendiente
        ? (_kAmber, 'Pendiente')
        : item.estado == 'resuelto'
            ? (_kGreen, 'Resuelto')
            : (_kMuted, item.estado);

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
                    color: _kRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.report_rounded, color: _kRed, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.motivo, style: _ts(14, FontWeight.w600, _kText)),
                      if (item.tipo != null)
                        Text(item.tipo!, style: _ts(12, FontWeight.w400, _kMuted)),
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
            if (item.descripcion != null && item.descripcion!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(item.descripcion!, style: _ts(13, FontWeight.w400, _kMuted)),
            ],
            const SizedBox(height: 10),
            if (item.denuncianteNombre != null)
              _InfoRow(icon: Icons.person_outline_rounded, text: 'Denunciante: ${item.denuncianteNombre}'),
            if (item.profesionalNombre != null)
              _InfoRow(icon: Icons.work_outline_rounded, text: 'Profesional: ${item.profesionalNombre}'),
            if (item.fechaCreacion != null)
              _InfoRow(icon: Icons.calendar_today_rounded, text: _fmt(item.fechaCreacion!)),
            if (item.notasAdmin != null && item.notasAdmin!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: _kGreen.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(item.notasAdmin!, style: _ts(12, FontWeight.w400, _kGreen)),
              ),
            ],
            if (onResolver != null && item.esPendiente) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => onResolver!(item),
                  icon: const Icon(Icons.gavel_rounded, size: 18),
                  label: Text('Resolver denuncia', style: _ts(14, FontWeight.w600, _kPrimary)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _kPrimary,
                    side: const BorderSide(color: _kPrimary),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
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

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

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

class _ErrorView extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;
  const _ErrorView({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: _kRed),
          const SizedBox(height: 16),
          Text(error, textAlign: TextAlign.center, style: _ts(14, FontWeight.w400, _kMuted)),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    ),
  );
}

class _ResolverResult {
  final String estado;
  final String? notas;
  _ResolverResult({required this.estado, this.notas});
}

class _ResolverDialog extends StatefulWidget {
  final Denuncia denuncia;
  const _ResolverDialog({required this.denuncia});

  @override
  State<_ResolverDialog> createState() => _ResolverDialogState();
}

class _ResolverDialogState extends State<_ResolverDialog> {
  final _notasCtrl = TextEditingController();
  String _estado = 'resuelto';

  @override
  void dispose() {
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Resolver denuncia', style: _ts(18, FontWeight.w700, _kText)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Motivo: ${widget.denuncia.motivo}', style: _ts(13, FontWeight.w500, _kText)),
          const SizedBox(height: 16),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'resuelto', label: Text('Resuelto')),
              ButtonSegment(value: 'desestimado', label: Text('Desestimado')),
            ],
            selected: {_estado},
            onSelectionChanged: (s) => setState(() => _estado = s.first),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notasCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Notas (opcional)',
              filled: true,
              fillColor: _kBg,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar', style: _ts(14, FontWeight.w500, _kMuted)),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context,
            _ResolverResult(estado: _estado, notas: _notasCtrl.text.isNotEmpty ? _notasCtrl.text : null)),
          style: FilledButton.styleFrom(backgroundColor: _kPrimary),
          child: Text('Confirmar', style: _ts(14, FontWeight.w600, Colors.white)),
        ),
      ],
    );
  }
}
