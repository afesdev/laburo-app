import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/models/resena.dart';
import 'package:oficiosapp/data/repositories/publicacione_repository.dart';
import 'package:oficiosapp/data/repositories/resena_repository.dart';
import 'package:oficiosapp/data/repositories/denuncia_repository.dart';
import 'package:oficiosapp/ui/features/publicaciones/view_models/publicacione_detail_view_model.dart';
import 'package:oficiosapp/ui/core/utils/date_utils.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/core/widgets/login_overlay.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/create_publication_screen.dart';

// ─── Paleta ───────────────────────────────────────────────────────────────────
const _c0 = Color(0xFF4F6EF7);
const _c2 = Color(0xFFEEF2FF);
const _cBg = Color(0xFFF4F6FB);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);
const _cStar = Color(0xFFF59E0B);

TextStyle _t(double sz, FontWeight w, Color c, {double? h, double? ls}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      height: h,
      letterSpacing: ls,
    );

class PublicacioneDetailScreen extends StatefulWidget {
  final int publicacioneId;
  final Publicacione? initialData;

  const PublicacioneDetailScreen({
    super.key,
    required this.publicacioneId,
    this.initialData,
  });

  @override
  State<PublicacioneDetailScreen> createState() =>
      _PublicacioneDetailScreenState();
}

class _PublicacioneDetailScreenState extends State<PublicacioneDetailScreen> {
  late final PublicacioneDetailViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = PublicacioneDetailViewModel(
      context.read<PublicacioneRepository>(),
      context.read<ResenaRepository>(),
      context.read<DenunciaRepository>(),
    );
    _vm.load(widget.publicacioneId);
  }

  bool _showResenaForm = false;

  void _editPublication(Publicacione pub) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreatePublicationScreen(
          profesionalId: pub.profesionalId,
          publicacion: pub,
        ),
      ),
    );
  }

  Future<void> _deletePublication(Publicacione pub) async {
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
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 30),
              ),
              const SizedBox(height: 20),
              Text('Eliminar publicación', style: _t(18, FontWeight.w800, _cText)),
              const SizedBox(height: 10),
              Text('¿Estás seguro de eliminar\nesta publicación?', style: _t(14, FontWeight.w400, _cSub), textAlign: TextAlign.center),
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
                        child: Center(child: Text('Cancelar', style: _t(14, FontWeight.w700, _cSub))),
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
                        child: Center(child: Text('Eliminar', style: _t(14, FontWeight.w700, Colors.white))),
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
    try {
      await _vm.remove();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  void _toggleResenaForm() {
    final authVm = context.read<AuthViewModel>();
    if (!authVm.isLoggedIn) {
      setState(() => _showResenaForm = !_showResenaForm);
      return;
    }
    setState(() => _showResenaForm = !_showResenaForm);
  }

  void _showDenunciaDialog() {
    final authVm = context.read<AuthViewModel>();
    if (!authVm.isLoggedIn) {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => Padding(
          padding: const EdgeInsets.all(16),
          child: const LoginOverlay(
            message: 'Inicia sesión para reportar esta publicación',
            icon: Icons.flag_rounded,
          ),
        ),
      );
      return;
    }
    showDialog(
      context: context,
      builder: (_) => _DenunciaDialog(
        tipo: 'publicacion',
        referenciaId: widget.publicacioneId,
        vm: _vm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: _cSurf,
        body: Consumer<PublicacioneDetailViewModel>(
          builder: (context, vm, child) {
            if (vm.loading && widget.initialData == null) {
              return const Center(child: CircularProgressIndicator(color: _c0));
            }

            final pub = vm.publicacione ?? widget.initialData;

            if (pub == null) {
              return _ErrorView(
                error: vm.error ?? 'No se encontró la publicación',
              );
            }

            final List<String> media = [];
            if (pub.imagenUrl != null) media.add(pub.imagenUrl!);
            if (pub.fotos != null) media.addAll(pub.fotos!);

            return CustomScrollView(
              slivers: [
                // ── AppBar con Carrusel ──────────────────────────────────────
                SliverAppBar(
                  expandedHeight: 450,
                  pinned: true,
                  stretch: true,
                  backgroundColor: _c0,
                  surfaceTintColor: Colors.transparent,
                  leading: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: CircleAvatar(
                      backgroundColor: Colors.black.withValues(alpha: 0.3),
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
                  actions: [
                    if (pub.profesional?.id ==
                        context.watch<AuthViewModel>().profesional?.id) ...[
                      _AppBarCircleBtn(
                        icon: Icons.edit_outlined,
                        onTap: () => _editPublication(pub),
                      ),
                      _AppBarCircleBtn(
                        icon: Icons.delete_outline_rounded,
                        onTap: () => _deletePublication(pub),
                      ),
                    ],
                    _AppBarCircleBtn(icon: Icons.share_rounded, onTap: () {}),
                    _AppBarCircleBtn(
                      icon: Icons.flag_outlined,
                      onTap: _showDenunciaDialog,
                    ),
                    const SizedBox(width: 8),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    stretchModes: const [StretchMode.zoomBackground],
                    background: _MediaCarousel(
                      media: media,
                      videoUrl: pub.videoUrl,
                    ),
                  ),
                ),

                // ── Contenido ───────────────────────────────────────────────
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      color: _cSurf,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(32),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Estrellas
                          if (vm.resenas.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 20),
                              child: Row(
                                children: [
                                  ...List.generate(5, (i) {
                                    final filled = i < vm.promedioResenas.round();
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 3),
                                      child: Icon(
                                        filled
                                            ? Icons.star_rounded
                                            : Icons.star_outline_rounded,
                                        color: _cStar,
                                        size: 20,
                                      ),
                                    );
                                  }),
                                  const SizedBox(width: 8),
                                  Text(
                                    vm.promedioResenas.toStringAsFixed(1),
                                    style: _t(16, FontWeight.w700, _cText),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '(${vm.resenas.length})',
                                    style: _t(14, FontWeight.w500, _cSub),
                                  ),
                                ],
                              ),
                            ),

                          // Título y Fecha
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  pub.titulo,
                                  style: _t(
                                    24,
                                    FontWeight.w800,
                                    _cText,
                                    h: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: _cSub,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                formatRelativeDate(pub.fechaCreacion),
                                style: _t(14, FontWeight.w500, _cSub),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),
                          const Divider(color: _cBord),
                          const SizedBox(height: 24),

                          // Descripción
                          Text(
                            'Descripción',
                            style: _t(16, FontWeight.w800, _cText),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            pub.descripcion ?? 'Sin descripción.',
                            style: _t(15, FontWeight.w400, _cSub, h: 1.6),
                          ),

                          const SizedBox(height: 32),
                          const Divider(color: _cBord),
                          const SizedBox(height: 24),

                          // Tarjeta del Profesional
                          Text(
                            'Publicado por',
                            style: _t(16, FontWeight.w800, _cText),
                          ),
                          const SizedBox(height: 16),
                          _ProfessionalCard(pub: pub),

                          const SizedBox(height: 32),
                          const Divider(color: _cBord),
                          const SizedBox(height: 32),

                          // ── Sección Reseñas ──────────────────────────────────
                          _ResenasSection(
                            vm: vm,
                            showForm: _showResenaForm,
                            onToggleForm: _toggleResenaForm,
                            publicacionId: widget.publicacioneId,
                            onFormSubmitted: () =>
                                setState(() => _showResenaForm = false),
                          ),

                          const SizedBox(height: 60),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),

      ),
    );
  }
}

// ─── Sección de reseñas (inline) ─────────────────────────────────────────────

class _ResenasSection extends StatelessWidget {
  final PublicacioneDetailViewModel vm;
  final bool showForm;
  final VoidCallback onToggleForm;
  final int publicacionId;
  final VoidCallback onFormSubmitted;

  const _ResenasSection({
    required this.vm,
    required this.showForm,
    required this.onToggleForm,
    required this.publicacionId,
    required this.onFormSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Encabezado
          Row(
            children: [
              Text('Reseñas', style: _t(16, FontWeight.w800, _cText)),
              const Spacer(),
            GestureDetector(
              onTap: onToggleForm,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: showForm ? _c0 : _c2,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      showForm ? Icons.close_rounded : Icons.edit_rounded,
                      size: 14,
                      color: showForm ? Colors.white : _c0,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      showForm ? 'Cancelar' : 'Escribir',
                      style: _t(
                        13,
                        FontWeight.w700,
                        showForm ? Colors.white : _c0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Formulario inline
        AnimatedSize(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOut,
          child: showForm
              ? Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Consumer<AuthViewModel>(
                    builder: (context, authVm, _) {
                      if (!authVm.isLoggedIn) {
                        return const LoginOverlay(
                          message: 'Inicia sesión para escribir una reseña',
                          icon: Icons.rate_review_rounded,
                        );
                      }
                      return _ResenaInlineForm(
                        vm: vm,
                        publicacionId: publicacionId,
                        onSubmitted: onFormSubmitted,
                      );
                    },
                  ),
                )
              : const SizedBox.shrink(),
        ),

        const SizedBox(height: 16),

        // Lista
        if (vm.loadingResenas)
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: CircularProgressIndicator(color: _c0, strokeWidth: 2),
            ),
          )
        else if (vm.resenas.isEmpty && !showForm)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
              color: _cBg,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _cBord),
            ),
            child: Column(
              children: [
                const Icon(Icons.rate_review_outlined, size: 36, color: _cSub),
                const SizedBox(height: 10),
                Text('Sin reseñas aún', style: _t(14, FontWeight.w600, _cSub)),
                const SizedBox(height: 4),
                Text(
                  'Sé el primero en opinar',
                  style: _t(13, FontWeight.w400, _cSub),
                ),
              ],
            ),
          )
        else
          Column(
            children: vm.resenas.map((r) => _ResenaItem(resena: r)).toList(),
          ),
      ],
    );
  }
}

// ─── Formulario inline de reseña ─────────────────────────────────────────────

class _ResenaInlineForm extends StatefulWidget {
  final PublicacioneDetailViewModel vm;
  final int publicacionId;
  final VoidCallback onSubmitted;

  const _ResenaInlineForm({
    required this.vm,
    required this.publicacionId,
    required this.onSubmitted,
  });

  @override
  State<_ResenaInlineForm> createState() => _ResenaInlineFormState();
}

class _ResenaInlineFormState extends State<_ResenaInlineForm> {
  int _puntuacion = 5;
  final _comentarioCtrl = TextEditingController();

  @override
  void dispose() {
    _comentarioCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _cBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cBord),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Tu calificación', style: _t(13, FontWeight.w600, _cSub)),
          const SizedBox(height: 10),
          Row(
            children: List.generate(5, (i) {
              final star = i + 1;
              return GestureDetector(
                onTap: () => setState(() => _puntuacion = star),
                child: Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(
                    star <= _puntuacion
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    color: _cStar,
                    size: 34,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 16),
          Text('Comentario (opcional)', style: _t(13, FontWeight.w600, _cSub)),
          const SizedBox(height: 8),
          TextField(
            controller: _comentarioCtrl,
            maxLines: 3,
            maxLength: 500,
            style: _t(14, FontWeight.w400, _cText),
            decoration: InputDecoration(
              hintText: 'Cuéntanos tu experiencia...',
              hintStyle: _t(14, FontWeight.w400, _cSub),
              filled: true,
              fillColor: _cSurf,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _cBord),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _cBord),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: _c0, width: 1.5),
              ),
              contentPadding: const EdgeInsets.all(14),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ListenableBuilder(
              listenable: widget.vm,
              builder: (context, _) {
                return ElevatedButton(
                  onPressed: widget.vm.submittingResena
                      ? null
                      : () async {
                          final ok = await widget.vm.enviarResena(
                            publicacionId: widget.publicacionId,
                            puntuacion: _puntuacion,
                            comentario: _comentarioCtrl.text.trim(),
                          );
                          if (!context.mounted) return;
                          widget.onSubmitted();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                ok
                                    ? 'Reseña enviada. ¡Gracias!'
                                    : widget.vm.submitError ??
                                          'Error al enviar',
                              ),
                              backgroundColor: ok ? _c0 : Colors.redAccent,
                            ),
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _c0,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: widget.vm.submittingResena
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Publicar reseña',
                          style: _t(15, FontWeight.w700, Colors.white),
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ResenaItem extends StatelessWidget {
  final Resena resena;
  const _ResenaItem({required this.resena});

  @override
  Widget build(BuildContext context) {
    final nombre = resena.cliente?.nombreCompleto ?? 'Usuario';
    final avatarUrl = resena.cliente?.fotoPerfilUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _cBord),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundImage: avatarUrl != null
                    ? CachedNetworkImageProvider(avatarUrl)
                    : null,
                backgroundColor: _c2,
                child: avatarUrl == null
                    ? Text(
                        nombre[0].toUpperCase(),
                        style: _t(13, FontWeight.w700, _c0),
                      )
                    : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nombre, style: _t(13, FontWeight.w700, _cText)),
                    if (resena.fechaCreacion != null)
                      Text(
                        formatRelativeDate(resena.fechaCreacion),
                        style: _t(11, FontWeight.w400, _cSub),
                      ),
                  ],
                ),
              ),
              _StarRow(puntuacion: resena.puntuacion),
            ],
          ),
          if (resena.comentario != null && resena.comentario!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              resena.comentario!,
              style: _t(14, FontWeight.w400, _cSub, h: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  final int puntuacion;
  const _StarRow({required this.puntuacion});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (i) {
        return Icon(
          i < puntuacion ? Icons.star_rounded : Icons.star_outline_rounded,
          color: _cStar,
          size: 14,
        );
      }),
    );
  }
}

// ─── Dialog de denuncia ───────────────────────────────────────────────────────

class _DenunciaDialog extends StatefulWidget {
  final String tipo;
  final int referenciaId;
  final PublicacioneDetailViewModel vm;

  const _DenunciaDialog({
    required this.tipo,
    required this.referenciaId,
    required this.vm,
  });

  @override
  State<_DenunciaDialog> createState() => _DenunciaDialogState();
}

class _DenunciaDialogState extends State<_DenunciaDialog> {
  static const _motivos = [
    'Contenido inapropiado',
    'Spam o publicidad engañosa',
    'Información falsa',
    'Conducta ofensiva',
    'Otro',
  ];

  String _motivoSeleccionado = 'Contenido inapropiado';
  final _descripcionCtrl = TextEditingController();

  @override
  void dispose() {
    _descripcionCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.flag_rounded,
              color: Colors.redAccent,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Text('Denunciar', style: _t(18, FontWeight.w800, _cText)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Motivo de la denuncia',
              style: _t(13, FontWeight.w600, _cSub),
            ),
            const SizedBox(height: 10),
            ..._motivos.map(
              (m) => RadioListTile<String>(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(m, style: _t(14, FontWeight.w500, _cText)),
                value: m,
                groupValue: _motivoSeleccionado,
                activeColor: _c0,
                onChanged: (v) => setState(() => _motivoSeleccionado = v!),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Detalles adicionales (opcional)',
              style: _t(13, FontWeight.w600, _cSub),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descripcionCtrl,
              maxLines: 3,
              maxLength: 300,
              style: _t(14, FontWeight.w400, _cText),
              decoration: InputDecoration(
                hintText: 'Describe el problema...',
                hintStyle: _t(14, FontWeight.w400, _cSub),
                filled: true,
                fillColor: _cBg,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _cBord),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _cBord),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: _c0, width: 1.5),
                ),
                contentPadding: const EdgeInsets.all(14),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancelar', style: _t(14, FontWeight.w600, _cSub)),
        ),
        ListenableBuilder(
          listenable: widget.vm,
          builder: (context, _) {
            return ElevatedButton(
              onPressed: widget.vm.submittingDenuncia
                  ? null
                  : () async {
                      final ok = await widget.vm.enviarDenuncia(
                        tipo: widget.tipo,
                        referenciaId: widget.referenciaId,
                        motivo: _motivoSeleccionado,
                        descripcion: _descripcionCtrl.text.trim(),
                      );
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok
                                ? 'Denuncia enviada. La revisaremos pronto.'
                                : widget.vm.submitError ?? 'Error al enviar',
                          ),
                          backgroundColor: ok ? _c0 : Colors.redAccent,
                        ),
                      );
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: widget.vm.submittingDenuncia
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Denunciar',
                      style: _t(14, FontWeight.w700, Colors.white),
                    ),
            );
          },
        ),
      ],
    );
  }
}

// ─── Resto de widgets (sin cambios) ──────────────────────────────────────────

class _MediaCarousel extends StatefulWidget {
  final List<String> media;
  final String? videoUrl;

  const _MediaCarousel({required this.media, this.videoUrl});

  @override
  State<_MediaCarousel> createState() => _MediaCarouselState();
}

class _MediaCarouselState extends State<_MediaCarousel> {
  int _current = 0;
  late PageController _pageCtrl;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController();
    _startAutoPlay();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageCtrl.dispose();
    super.dispose();
  }

  void _startAutoPlay() {
    _timer?.cancel();
    final total =
        widget.media.length +
        (widget.videoUrl != null && widget.videoUrl!.isNotEmpty ? 1 : 0);
    if (total <= 1) return;
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted) return;
      final next = (_current + 1) % total;
      _pageCtrl.animateToPage(
        next,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  void _onPageChanged(int i) {
    setState(() => _current = i);
    _startAutoPlay();
  }

  void _openFullScreen(BuildContext context) {
    final hasVideo = widget.videoUrl != null && widget.videoUrl!.isNotEmpty;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _FullScreenMediaPage(
          media: widget.media,
          videoUrl: widget.videoUrl,
          initialIndex: _current,
          hasVideo: hasVideo,
          total: widget.media.length + (hasVideo ? 1 : 0),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasVideo = widget.videoUrl != null && widget.videoUrl!.isNotEmpty;
    final total = widget.media.length + (hasVideo ? 1 : 0);

    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<UserScrollNotification>(
          onNotification: (_) {
            _startAutoPlay();
            return false;
          },
          child: PageView.builder(
            controller: _pageCtrl,
            onPageChanged: _onPageChanged,
            itemCount: total,
            itemBuilder: (context, i) {
              if (hasVideo && i == total - 1) {
                return _VideoWidget(url: widget.videoUrl!);
              }
              return GestureDetector(
                onTap: () => _openFullScreen(context),
                behavior: HitTestBehavior.opaque,
                child: CachedNetworkImage(
                  imageUrl: widget.media[i],
                  fit: BoxFit.cover,
                  placeholder: (_, _) => Container(color: _c2),
                ),
              );
            },
          ),
        ),
        const IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black26, Colors.transparent],
              ),
            ),
          ),
        ),
        if (total > 1)
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(total, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: _current == i ? 24 : 8,
                  height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: _current == i ? Colors.white : Colors.white54,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _VideoWidget extends StatefulWidget {
  final String url;
  const _VideoWidget({required this.url});

  @override
  State<_VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<_VideoWidget> {
  late VideoPlayerController _videoCtrl;
  ChewieController? _chewieCtrl;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  Future<void> _initVideo() async {
    _videoCtrl = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    await _videoCtrl.initialize();
    _chewieCtrl = ChewieController(
      videoPlayerController: _videoCtrl,
      aspectRatio: _videoCtrl.value.aspectRatio,
      autoPlay: false,
      looping: false,
      materialProgressColors: ChewieProgressColors(
        playedColor: _c0,
        handleColor: _c0,
        backgroundColor: Colors.white24,
        bufferedColor: Colors.white54,
      ),
    );
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _videoCtrl.dispose();
    _chewieCtrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_chewieCtrl != null &&
        _chewieCtrl!.videoPlayerController.value.isInitialized) {
      return Container(
        color: Colors.black,
        child: Chewie(controller: _chewieCtrl!),
      );
    }
    return const Center(child: CircularProgressIndicator(color: Colors.white));
  }
}

class _FullScreenMediaPage extends StatefulWidget {
  final List<String> media;
  final String? videoUrl;
  final int initialIndex;
  final bool hasVideo;
  final int total;

  const _FullScreenMediaPage({
    required this.media,
    this.videoUrl,
    required this.initialIndex,
    required this.hasVideo,
    required this.total,
  });

  @override
  State<_FullScreenMediaPage> createState() => _FullScreenMediaPageState();
}

class _FullScreenMediaPageState extends State<_FullScreenMediaPage> {
  late int _current;
  late PageController _pageCtrl;

  @override
  void initState() {
    super.initState();
    _current = widget.initialIndex;
    _pageCtrl = PageController(initialPage: _current);
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded, color: Colors.white, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '${_current + 1} / ${widget.total}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: _pageCtrl,
            onPageChanged: (i) => setState(() => _current = i),
            itemCount: widget.total,
            itemBuilder: (context, i) {
              if (widget.hasVideo && i == widget.total - 1) {
                return Center(child: _VideoWidget(url: widget.videoUrl!));
              }
              return InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: widget.media[i],
                    fit: BoxFit.contain,
                    placeholder: (_, _) => const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                ),
              );
            },
          ),
          if (widget.total > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.total, (i) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: _current == i ? 24 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: _current == i ? Colors.white : Colors.white54,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ),
        ],
      ),
    );
  }
}

class _AppBarCircleBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _AppBarCircleBtn({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: CircleAvatar(
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        child: IconButton(
          icon: Icon(icon, color: Colors.white, size: 18),
          onPressed: onTap,
        ),
      ),
    );
  }
}

class _ProfessionalCard extends StatelessWidget {
  final Publicacione pub;
  const _ProfessionalCard({required this.pub});

  @override
  Widget build(BuildContext context) {
    final prof = pub.profesional;
    final nombre = prof?.usuario?.nombreCompleto ?? 'Profesional';
    final categoria = prof?.categoria?.nombre ?? '';
    final avatarUrl = prof?.fotoPerfilUrl;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cBord),
      ),
      child: Row(
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _c2,
              border: Border.all(color: Colors.white, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: avatarUrl != null
                ? CachedNetworkImage(imageUrl: avatarUrl, fit: BoxFit.cover)
                : Center(
                    child: Text(nombre[0].toUpperCase(),
                        style: _t(18, FontWeight.w700, _c0)),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre, style: _t(15, FontWeight.w700, _cText)),
                if (categoria.isNotEmpty)
                  Text(categoria, style: _t(13, FontWeight.w500, _c0)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfesionalDetailScreen(
                    profesionalId: pub.profesionalId),
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _c0,
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: const Size(0, 40),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Ver perfil',
                style: _t(13, FontWeight.w700, Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  const _ErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                color: Colors.redAccent,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                error,
                textAlign: TextAlign.center,
                style: _t(16, FontWeight.w600, _cText),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Volver'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
