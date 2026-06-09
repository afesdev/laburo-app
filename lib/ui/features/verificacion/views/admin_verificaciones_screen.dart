import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/repositories/verificacion_repository.dart';
import 'package:oficiosapp/data/models/verificacione.dart';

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

class AdminVerificacionesScreen extends StatefulWidget {
  const AdminVerificacionesScreen({super.key});

  @override
  State<AdminVerificacionesScreen> createState() =>
      _AdminVerificacionesScreenState();
}

class _AdminVerificacionesScreenState extends State<AdminVerificacionesScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  List<Verificacione>? _pendientes;
  List<Verificacione>? _historial;
  bool _loadingPendientes = true;
  bool _loadingHistorial = true;
  String? _errorPendientes;
  String? _errorHistorial;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPendientes();
    _loadHistorial();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadPendientes() async {
    setState(() {
      _loadingPendientes = true;
      _errorPendientes = null;
    });
    try {
      final items = await context.read<VerificacionRepository>().pendientes();
      if (mounted) setState(() { _pendientes = items; _loadingPendientes = false; });
    } catch (e) {
      if (mounted) setState(() { _errorPendientes = e.toString(); _loadingPendientes = false; });
    }
  }

  Future<void> _loadHistorial() async {
    setState(() {
      _loadingHistorial = true;
      _errorHistorial = null;
    });
    try {
      final all = await context.read<VerificacionRepository>().todas();
      final hist = all.where((v) => !v.esPendiente).toList();
      if (mounted) setState(() { _historial = hist; _loadingHistorial = false; });
    } catch (e) {
      if (mounted) setState(() { _errorHistorial = e.toString(); _loadingHistorial = false; });
    }
  }

  void _revisar(Verificacione v) async {
    final result = await showDialog<_ReviewResult>(
      context: context,
      builder: (_) => _ReviewDialog(verificacion: v),
    );
    if (result == null) return;

    try {
      await context.read<VerificacionRepository>().revisar(
        id: v.id!,
        estado: result.aprobado ? 'aprobado' : 'rechazado',
        notasAdmin: result.notas,
      );
      _loadPendientes();
      _loadHistorial();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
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
        title: Text('Verificaciones', style: _ts(18, FontWeight.w700, _kText)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            color: _kMuted,
            onPressed: () { _loadPendientes(); _loadHistorial(); },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelStyle: _ts(14, FontWeight.w600, _kPrimary),
          unselectedLabelStyle: _ts(14, FontWeight.w500, _kMuted),
          indicatorColor: _kPrimary,
          tabs: [
            Tab(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pendientes'),
                  if (_pendientes != null && _pendientes!.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: _kAmber,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_pendientes!.length}',
                        style: _ts(11, FontWeight.w700, Colors.white),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Tab(text: 'Historial'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _ListTab(
            loading: _loadingPendientes,
            error: _errorPendientes,
            items: _pendientes,
            onRetry: _loadPendientes,
            emptyIcon: Icons.verified_rounded,
            emptyTitle: 'Sin solicitudes pendientes',
            emptySubtitle: 'Todas las verificaciones han sido revisadas.',
            itemBuilder: (v) => _VerificacionCard(
              item: v,
              onReview: () => _revisar(v),
            ),
          ),
          _ListTab(
            loading: _loadingHistorial,
            error: _errorHistorial,
            items: _historial,
            onRetry: _loadHistorial,
            emptyIcon: Icons.history_rounded,
            emptyTitle: 'Sin historial aún',
            emptySubtitle: 'Las verificaciones revisadas aparecerán aquí.',
            itemBuilder: (v) => _VerificacionCard(item: v),
          ),
        ],
      ),
    );
  }
}

// ── Lista genérica reutilizable ────────────────────────────────────────────────

class _ListTab extends StatelessWidget {
  final bool loading;
  final String? error;
  final List<Verificacione>? items;
  final VoidCallback onRetry;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;
  final Widget Function(Verificacione) itemBuilder;

  const _ListTab({
    required this.loading,
    required this.error,
    required this.items,
    required this.onRetry,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    if (error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: _kRed),
              const SizedBox(height: 16),
              Text(error!, textAlign: TextAlign.center, style: _ts(14, FontWeight.w400, _kMuted)),
              const SizedBox(height: 16),
              FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
            ],
          ),
        ),
      );
    }

    if (items == null || items!.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72, height: 72,
                decoration: BoxDecoration(color: _kPrimTint, borderRadius: BorderRadius.circular(24)),
                child: Icon(emptyIcon, size: 36, color: _kPrimary),
              ),
              const SizedBox(height: 20),
              Text(emptyTitle, style: _ts(18, FontWeight.w600, _kText)),
              const SizedBox(height: 6),
              Text(emptySubtitle, textAlign: TextAlign.center, style: _ts(14, FontWeight.w400, _kMuted)),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async => onRetry(),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items!.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => itemBuilder(items![i]),
      ),
    );
  }
}

// ── Tarjeta de verificación ────────────────────────────────────────────────────

class _VerificacionCard extends StatelessWidget {
  final Verificacione item;
  final VoidCallback? onReview;

  const _VerificacionCard({required this.item, this.onReview});

  @override
  Widget build(BuildContext context) {
    final (badgeColor, badgeText) = switch (item.estado) {
      'aprobado' => (_kGreen, 'Aprobada'),
      'rechazado' => (_kRed, 'Rechazada'),
      _ => (_kAmber, 'Pendiente'),
    };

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
            // Cabecera: nombre + badge
            Row(
              children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(color: _kPrimTint, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.person_rounded, color: _kPrimary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.profesionalNombre ?? '—',
                        style: _ts(15, FontWeight.w600, _kText),
                      ),
                      const SizedBox(height: 2),
                      Text(item.tipoDocumento, style: _ts(13, FontWeight.w400, _kMuted)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(badgeText, style: _ts(12, FontWeight.w600, badgeColor)),
                ),
              ],
            ),

            // Fecha
            if (item.fechaSolicitud != null) ...[
              const SizedBox(height: 8),
              Text(
                'Solicitado: ${_formatDate(item.fechaSolicitud!)}',
                style: _ts(12, FontWeight.w400, _kMuted),
              ),
            ],
            if (item.fechaResolucion != null) ...[
              const SizedBox(height: 2),
              Text(
                'Resuelto: ${_formatDate(item.fechaResolucion!)}',
                style: _ts(12, FontWeight.w400, _kMuted),
              ),
            ],

            // Fotos del documento (frente + trasera lado a lado)
            if (item.documentoUrl != null || item.documentoTraseroUrl != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (item.documentoUrl != null)
                    Expanded(
                      child: _DocImage(
                        url: item.documentoUrl!,
                        label: 'Frente',
                        onTap: () => _showImage(context, item.documentoUrl!, 'Documento — Frente'),
                      ),
                    ),
                  if (item.documentoUrl != null && item.documentoTraseroUrl != null)
                    const SizedBox(width: 8),
                  if (item.documentoTraseroUrl != null)
                    Expanded(
                      child: _DocImage(
                        url: item.documentoTraseroUrl!,
                        label: 'Trasera',
                        onTap: () => _showImage(context, item.documentoTraseroUrl!, 'Documento — Trasera'),
                      ),
                    ),
                ],
              ),
            ],

            // Selfie
            if (item.selfieUrl != null) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _showImage(context, item.selfieUrl!, 'Selfie'),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: item.selfieUrl!,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, _) => _placeholder(),
                    errorWidget: (_, _, _) => _brokenImage(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Selfie', style: _ts(11, FontWeight.w500, _kMuted)),
              ),
            ],

            // Notas del admin (en historial)
            if (item.notasAdmin != null && item.notasAdmin!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: (item.esRechazado ? _kRed : _kGreen).withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  item.notasAdmin!,
                  style: _ts(12, FontWeight.w400, item.esRechazado ? _kRed : _kGreen),
                ),
              ),
            ],

            // Botón revisar (solo en pendientes)
            if (onReview != null) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onReview,
                  icon: const Icon(Icons.gavel_rounded, size: 18),
                  label: Text('Revisar solicitud', style: _ts(14, FontWeight.w600, _kPrimary)),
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

  void _showImage(BuildContext context, String url, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            title: Text(title, style: _ts(16, FontWeight.w600, Colors.white)),
            elevation: 0,
          ),
          body: Center(
            child: InteractiveViewer(
              child: CachedNetworkImage(imageUrl: url, fit: BoxFit.contain),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Widget _placeholder() => Container(
    height: 130, color: _kBg,
    child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
  );

  Widget _brokenImage() => Container(
    height: 130, color: _kBg,
    child: const Center(child: Icon(Icons.broken_image, color: _kMuted)),
  );
}

// ── Imagen de documento con etiqueta ──────────────────────────────────────────

class _DocImage extends StatelessWidget {
  final String url;
  final String label;
  final VoidCallback onTap;

  const _DocImage({required this.url, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: url,
              height: 130,
              width: double.infinity,
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(
                height: 130, color: _kBg,
                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              errorWidget: (_, _, _) => Container(
                height: 130, color: _kBg,
                child: const Center(child: Icon(Icons.broken_image, color: _kMuted)),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: _ts(11, FontWeight.w500, _kMuted)),
      ],
    );
  }
}

// ── Diálogo de revisión ────────────────────────────────────────────────────────

class _ReviewResult {
  final bool aprobado;
  final String? notas;
  _ReviewResult({required this.aprobado, this.notas});
}

class _ReviewDialog extends StatefulWidget {
  final Verificacione verificacion;
  const _ReviewDialog({required this.verificacion});

  @override
  State<_ReviewDialog> createState() => _ReviewDialogState();
}

class _ReviewDialogState extends State<_ReviewDialog> {
  final _notasCtrl = TextEditingController();

  @override
  void dispose() {
    _notasCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Revisar verificación', style: _ts(18, FontWeight.w700, _kText)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.verificacion.profesionalNombre != null)
            Text(
              widget.verificacion.profesionalNombre!,
              style: _ts(14, FontWeight.w600, _kText),
            ),
          const SizedBox(height: 4),
          Text(
            'Documento: ${widget.verificacion.tipoDocumento}',
            style: _ts(13, FontWeight.w400, _kMuted),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notasCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: 'Notas para el profesional (opcional)',
              filled: true,
              fillColor: _kBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: _kBorder),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar', style: _ts(14, FontWeight.w500, _kMuted)),
        ),
        FilledButton.tonal(
          onPressed: () => Navigator.pop(
            context,
            _ReviewResult(
              aprobado: false,
              notas: _notasCtrl.text.isNotEmpty ? _notasCtrl.text : null,
            ),
          ),
          style: FilledButton.styleFrom(backgroundColor: _kRed.withValues(alpha: 0.15)),
          child: Text('Rechazar', style: _ts(14, FontWeight.w600, _kRed)),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            _ReviewResult(
              aprobado: true,
              notas: _notasCtrl.text.isNotEmpty ? _notasCtrl.text : null,
            ),
          ),
          style: FilledButton.styleFrom(backgroundColor: _kGreen),
          child: Text('Aprobar', style: _ts(14, FontWeight.w600, Colors.white)),
        ),
      ],
    );
  }
}
