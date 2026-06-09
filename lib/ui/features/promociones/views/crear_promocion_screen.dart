import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:oficiosapp/data/models/promocion.dart';
import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/repositories/promocion_repository.dart';
import 'package:oficiosapp/data/repositories/publicacione_repository.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/promociones/view_models/mis_promociones_view_model.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kAccent = Color(0xFF7C3AED);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kBorder = Color(0xFFE4E4E7);
const _kBg = Color(0xFFF8F8FF);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

// ── Wizard ────────────────────────────────────────────────────────────────────
class CrearPromocionScreen extends StatefulWidget {
  const CrearPromocionScreen({super.key});

  @override
  State<CrearPromocionScreen> createState() => _CrearPromocionScreenState();
}

class _CrearPromocionScreenState extends State<CrearPromocionScreen> {
  final _pageCtrl = PageController();
  int _step = 0;
  static const int _totalSteps = 4;

  // Selecciones del wizard
  String? _tipo; // 'banner' | 'perfil' | 'publicacion'
  PlanPromocion? _plan;
  List<PlanPromocion> _planes = [];
  bool _loadingPlanes = true;
  String? _errorPlanes;

  // Step 3 — detalles
  String? _imagenUrl; // banner
  bool _subiendoImagen = false;
  final _tituloCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _mensajeCtrl = TextEditingController();
  Publicacione? _pubSeleccionada;
  List<Publicacione> _misPublicaciones = [];
  bool _loadingPubs = false;

  // Step 4 — pago
  String _metodo = 'nequi';
  final _refCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();
  bool _enviando = false;

  late final MisPromocionesViewModel _vm;
  late final PromocionRepository _promoRepo;
  late final PublicacioneRepository _pubRepo;

  @override
  void initState() {
    super.initState();
    _promoRepo = context.read<PromocionRepository>();
    _pubRepo = context.read<PublicacioneRepository>();
    _vm = MisPromocionesViewModel(_promoRepo);
    _refCtrl.addListener(() => setState(() {}));
    _cargarPlanes();
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _tituloCtrl.dispose();
    _descCtrl.dispose();
    _mensajeCtrl.dispose();
    _refCtrl.dispose();
    _notasCtrl.dispose();
    _vm.dispose();
    super.dispose();
  }

  Future<void> _cargarPlanes() async {
    try {
      final planes = await _promoRepo.getPlanes();
      if (mounted) {
        setState(() {
          _planes = planes;
          _loadingPlanes = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingPlanes = false;
          _errorPlanes = e.toString();
        });
      }
    }
  }

  Future<void> _cargarMisPublicaciones() async {
    final prof = context.read<AuthViewModel>().profesional;
    if (prof == null) return;
    setState(() => _loadingPubs = true);
    try {
      final res = await _pubRepo.getByProfesional(prof.id, limit: 50);
      if (mounted) {
        setState(() {
          _misPublicaciones = res.data;
          _loadingPubs = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loadingPubs = false);
    }
  }

  void _goToStep(int step) {
    setState(() => _step = step);
    _pageCtrl.animateToPage(
      step,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  bool get _puedeAvanzar {
    switch (_step) {
      case 0:
        return _tipo != null;
      case 1:
        return _plan != null;
      case 2:
        if (_tipo == 'banner') return _imagenUrl != null;
        if (_tipo == 'publicacion') return _pubSeleccionada != null;
        return true;
      case 3:
        return _refCtrl.text.trim().isNotEmpty;
      default:
        return false;
    }
  }

  String get _mensajeValidacion {
    switch (_step) {
      case 0:
        return 'Selecciona el tipo de promoción para continuar';
      case 1:
        return 'Selecciona un plan para continuar';
      case 2:
        if (_tipo == 'banner') return 'Sube una imagen para el banner';
        if (_tipo == 'publicacion') return 'Selecciona una publicación';
        return '';
      case 3:
        return 'Ingresa la referencia del pago';
      default:
        return '';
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
          icon: const Icon(Icons.close_rounded, color: _kText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Nueva Promoción', style: _ts(17, FontWeight.w700, _kText)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: _ProgressBar(step: _step, total: _totalSteps),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageCtrl,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _StepTipo(
                  selected: _tipo,
                  onSelect: (t) {
                    setState(() => _tipo = t);
                    if (t == 'publicacion') _cargarMisPublicaciones();
                  },
                ),
                _StepPlan(
                  planes: _planes,
                  loading: _loadingPlanes,
                  error: _errorPlanes,
                  selected: _plan,
                  onSelect: (p) => setState(() => _plan = p),
                  onRetry: () {
                    setState(() {
                      _loadingPlanes = true;
                      _errorPlanes = null;
                    });
                    _cargarPlanes();
                  },
                ),
                _StepDetalle(
                  tipo: _tipo ?? '',
                  imagenUrl: _imagenUrl,
                  subiendoImagen: _subiendoImagen,
                  tituloCtrl: _tituloCtrl,
                  descCtrl: _descCtrl,
                  mensajeCtrl: _mensajeCtrl,
                  publicaciones: _misPublicaciones,
                  loadingPubs: _loadingPubs,
                  pubSeleccionada: _pubSeleccionada,
                  onPickImage: _pickImage,
                  onSelectPub: (p) => setState(() => _pubSeleccionada = p),
                ),
                _StepPago(
                  plan: _plan,
                  metodo: _metodo,
                  refCtrl: _refCtrl,
                  notasCtrl: _notasCtrl,
                  enviando: _enviando,
                  onMetodoChange: (m) => setState(() => _metodo = m),
                ),
              ],
            ),
          ),
          _BottomBar(
            step: _step,
            total: _totalSteps,
            puedeAvanzar: _puedeAvanzar,
            enviando: _enviando,
            onBack: _step == 0 ? null : () => _goToStep(_step - 1),
            onNext: _enviando
                ? null
                : () {
                    if (!_puedeAvanzar) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(_mensajeValidacion),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: const Color(0xFFDC2626),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                      return;
                    }
                    if (_step < _totalSteps - 1) {
                      _goToStep(_step + 1);
                    } else {
                      _enviar();
                    }
                  },
            isLast: _step == _totalSteps - 1,
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (file == null) return;
    setState(() => _subiendoImagen = true);
    try {
      final url = await _promoRepo.subirImagenBanner(file.path);
      if (mounted) {
        setState(() {
          _imagenUrl = url;
          _subiendoImagen = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _subiendoImagen = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error subiendo imagen: $e'),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _enviar() async {
    if (_refCtrl.text.trim().isEmpty) return;
    setState(() => _enviando = true);

    // 1 — Construir body para crear la promoción
    final body = <String, dynamic>{
      'plan_id': _plan!.id,
      'tipo': _tipo,
      if (_tipo == 'banner') ...{
        'imagen_url': _imagenUrl,
        if (_tituloCtrl.text.isNotEmpty) 'titulo': _tituloCtrl.text.trim(),
        if (_descCtrl.text.isNotEmpty) 'descripcion': _descCtrl.text.trim(),
      },
      if (_tipo == 'perfil' && _mensajeCtrl.text.isNotEmpty)
        'mensaje_personalizado': _mensajeCtrl.text.trim(),
      if (_tipo == 'publicacion') 'publicacion_id': _pubSeleccionada!.id,
    };

    try {
      // 2 — Crear la promoción
      final promo = await _promoRepo.crear(body);

      // 3 — Registrar el pago
      await _promoRepo.registrarPago(promo.id, {
        'monto': _plan!.precio,
        'metodo_pago': _metodo,
        'referencia_externa': _refCtrl.text.trim(),
        if (_notasCtrl.text.isNotEmpty) 'notas': _notasCtrl.text.trim(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              '¡Promoción creada! En revisión. Te notificaremos pronto.',
            ),
            backgroundColor: Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _enviando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString()),
            backgroundColor: const Color(0xFFDC2626),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

// ── Progress bar ──────────────────────────────────────────────────────────────
class _ProgressBar extends StatelessWidget {
  final int step;
  final int total;
  const _ProgressBar({required this.step, required this.total});

  @override
  Widget build(BuildContext context) => LinearProgressIndicator(
    value: (step + 1) / total,
    backgroundColor: const Color(0xFFE4E4E7),
    valueColor: const AlwaysStoppedAnimation(_kPrimary),
    minHeight: 3,
  );
}

// ── Bottom bar ────────────────────────────────────────────────────────────────
class _BottomBar extends StatelessWidget {
  final int step;
  final int total;
  final bool puedeAvanzar;
  final bool enviando;
  final bool isLast;
  final VoidCallback? onBack;
  final VoidCallback?
  onNext; // siempre viene con callback; la validación es interna
  const _BottomBar({
    required this.step,
    required this.total,
    required this.puedeAvanzar,
    required this.enviando,
    required this.isLast,
    this.onBack,
    this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final labels = ['Tipo', 'Plan', 'Detalle', 'Pago'];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).padding.bottom + 12,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: enviando ? null : onNext,
              style: ElevatedButton.styleFrom(
                backgroundColor: puedeAvanzar
                    ? _kPrimary
                    : const Color(0xFFD1D5DB),
                foregroundColor: puedeAvanzar
                    ? Colors.white
                    : const Color(0xFF6B7280),
                disabledBackgroundColor: const Color(0xFFD1D5DB),
                elevation: 0,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: enviando
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      isLast ? 'Enviar solicitud' : 'Continuar',
                      style: _ts(
                        15,
                        FontWeight.w700,
                        puedeAvanzar ? Colors.white : const Color(0xFF6B7280),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Paso ${step + 1} de $total — ${labels[step]}',
            style: _ts(12, FontWeight.w500, _kMuted),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              if (onBack != null)
                OutlinedButton(
                  onPressed: onBack,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD1D5DB)),
                    foregroundColor: _kText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 14,
                    ),
                  ),
                  child: Text('Atrás', style: _ts(14, FontWeight.w600, _kText)),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// STEP 1 — Tipo de promoción
// ══════════════════════════════════════════════════════════════════════════════
class _StepTipo extends StatelessWidget {
  final String? selected;
  final ValueChanged<String> onSelect;
  const _StepTipo({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final tipos = [
      _TipoOpt(
        value: 'banner',
        icon: Icons.image_rounded,
        title: 'Banner',
        desc:
            'Imagen publicitaria en el carrusel principal del home. Máxima visibilidad.',
        color: const Color(0xFF4F46E5),
      ),
      _TipoOpt(
        value: 'perfil',
        icon: Icons.person_pin_rounded,
        title: 'Perfil Destacado',
        desc:
            'Tu tarjeta de profesional aparece resaltada entre las publicaciones del feed.',
        color: const Color(0xFF7C3AED),
      ),
      _TipoOpt(
        value: 'publicacion',
        icon: Icons.photo_library_rounded,
        title: 'Publicación',
        desc:
            'Destaca una de tus publicaciones existentes entre el feed de usuarios.',
        color: const Color(0xFF0891B2),
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '¿Qué quieres promocionar?',
            style: _ts(20, FontWeight.w700, _kText),
          ),
          const SizedBox(height: 6),
          Text(
            'Selecciona el tipo de promoción.',
            style: _ts(14, FontWeight.w400, _kMuted),
          ),
          const SizedBox(height: 24),
          ...tipos.map(
            (t) => _TipoCard(
              opt: t,
              selected: selected == t.value,
              onSelect: onSelect,
            ),
          ),
        ],
      ),
    );
  }
}

class _TipoOpt {
  final String value;
  final IconData icon;
  final String title;
  final String desc;
  final Color color;
  const _TipoOpt({
    required this.value,
    required this.icon,
    required this.title,
    required this.desc,
    required this.color,
  });
}

class _TipoCard extends StatelessWidget {
  final _TipoOpt opt;
  final bool selected;
  final ValueChanged<String> onSelect;
  const _TipoCard({
    required this.opt,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => onSelect(opt.value),
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: selected ? opt.color.withValues(alpha: 0.06) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? opt.color : _kBorder,
          width: selected ? 2 : 1,
        ),
        boxShadow: [
          if (selected)
            BoxShadow(
              color: opt.color.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: selected ? opt.color : opt.color.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              opt.icon,
              color: selected ? Colors.white : opt.color,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(opt.title, style: _ts(15, FontWeight.w700, _kText)),
                const SizedBox(height: 4),
                Text(
                  opt.desc,
                  style: _ts(
                    12,
                    FontWeight.w400,
                    _kMuted,
                  ).copyWith(height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? opt.color : Colors.transparent,
              border: Border.all(
                color: selected ? opt.color : _kBorder,
                width: 2,
              ),
            ),
            child: selected
                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                : null,
          ),
        ],
      ),
    ),
  );
}

// ══════════════════════════════════════════════════════════════════════════════
// STEP 2 — Plan
// ══════════════════════════════════════════════════════════════════════════════
class _StepPlan extends StatelessWidget {
  final List<PlanPromocion> planes;
  final bool loading;
  final String? error;
  final PlanPromocion? selected;
  final ValueChanged<PlanPromocion> onSelect;
  final VoidCallback? onRetry;
  const _StepPlan({
    required this.planes,
    required this.loading,
    this.error,
    required this.selected,
    required this.onSelect,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final highlights = [
      [
        'Básico',
        '10 días de visibilidad',
        Icons.star_outline_rounded,
        const Color(0xFF6B7280),
      ],
      ['Pro', 'Posición preferente', Icons.star_half_rounded, _kPrimary],
      [
        'Premium',
        'Máxima exposición',
        Icons.star_rounded,
        const Color(0xFFD97706),
      ],
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Elige un plan', style: _ts(20, FontWeight.w700, _kText)),
          const SizedBox(height: 6),
          Text(
            'Todos los planes incluyen impresiones ilimitadas.',
            style: _ts(14, FontWeight.w400, _kMuted),
          ),
          const SizedBox(height: 24),
          if (loading)
            const Center(child: CircularProgressIndicator(color: _kPrimary))
          else if (error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      size: 48,
                      color: _kMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudieron cargar los planes',
                      style: _ts(15, FontWeight.w600, _kText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      error!,
                      style: _ts(12, FontWeight.w400, _kMuted),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            )
          else if (planes.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 48,
                      color: _kMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No hay planes disponibles',
                      style: _ts(15, FontWeight.w600, _kText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Por el momento no hay planes activos.\nIntenta de nuevo más tarde.',
                      style: _ts(12, FontWeight.w400, _kMuted),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...planes.asMap().entries.map((e) {
              final plan = e.value;
              final hi = e.key < highlights.length ? highlights[e.key] : null;
              final hiColor = (hi?[3] as Color?) ?? _kPrimary;
              final sel = selected?.id == plan.id;
              return GestureDetector(
                onTap: () => onSelect(plan),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: sel ? hiColor.withValues(alpha: 0.06) : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: sel ? hiColor : _kBorder,
                      width: sel ? 2 : 1,
                    ),
                    boxShadow: [
                      if (sel)
                        BoxShadow(
                          color: hiColor.withValues(alpha: 0.12),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(
                        hi?[2] as IconData? ?? Icons.workspace_premium_rounded,
                        size: 28,
                        color: sel ? hiColor : hiColor.withValues(alpha: 0.4),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  plan.nombre,
                                  style: _ts(16, FontWeight.w700, _kText),
                                ),
                                if (plan.posicionPreferente == 1) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFD97706),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      'Popular',
                                      style: _ts(
                                        9,
                                        FontWeight.w700,
                                        Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              hi?[1] as String? ?? '',
                              style: _ts(12, FontWeight.w500, _kMuted),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  plan.precioFormateado,
                                  style: _ts(15, FontWeight.w700, hiColor),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '· ${plan.duracionDias} días',
                                  style: _ts(12, FontWeight.w500, _kMuted),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: sel ? hiColor : Colors.transparent,
                          border: Border.all(
                            color: sel ? hiColor : _kBorder,
                            width: 2,
                          ),
                        ),
                        child: sel
                            ? const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// STEP 3 — Detalle
// ══════════════════════════════════════════════════════════════════════════════
class _StepDetalle extends StatelessWidget {
  final String tipo;
  final String? imagenUrl;
  final bool subiendoImagen;
  final TextEditingController tituloCtrl;
  final TextEditingController descCtrl;
  final TextEditingController mensajeCtrl;
  final List<Publicacione> publicaciones;
  final bool loadingPubs;
  final Publicacione? pubSeleccionada;
  final VoidCallback onPickImage;
  final ValueChanged<Publicacione> onSelectPub;

  const _StepDetalle({
    required this.tipo,
    required this.imagenUrl,
    required this.subiendoImagen,
    required this.tituloCtrl,
    required this.descCtrl,
    required this.mensajeCtrl,
    required this.publicaciones,
    required this.loadingPubs,
    required this.pubSeleccionada,
    required this.onPickImage,
    required this.onSelectPub,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detalle de tu promoción',
            style: _ts(20, FontWeight.w700, _kText),
          ),
          const SizedBox(height: 6),
          Text(
            tipo == 'banner'
                ? 'Agrega la imagen y texto de tu banner.'
                : tipo == 'perfil'
                ? 'Agrega un mensaje personalizado (opcional).'
                : 'Selecciona una de tus publicaciones.',
            style: _ts(14, FontWeight.w400, _kMuted),
          ),
          const SizedBox(height: 24),

          if (tipo == 'banner')
            _BannerDetalle(
              imagenUrl: imagenUrl,
              subiendoImagen: subiendoImagen,
              onPickImage: onPickImage,
              tituloCtrl: tituloCtrl,
              descCtrl: descCtrl,
            ),
          if (tipo == 'perfil') _PerfilDetalle(mensajeCtrl: mensajeCtrl),
          if (tipo == 'publicacion')
            _PublicacionDetalle(
              publicaciones: publicaciones,
              loading: loadingPubs,
              selected: pubSeleccionada,
              onSelect: onSelectPub,
            ),
        ],
      ),
    );
  }
}

class _BannerDetalle extends StatelessWidget {
  final String? imagenUrl;
  final bool subiendoImagen;
  final VoidCallback onPickImage;
  final TextEditingController tituloCtrl;
  final TextEditingController descCtrl;
  const _BannerDetalle({
    required this.imagenUrl,
    required this.subiendoImagen,
    required this.onPickImage,
    required this.tituloCtrl,
    required this.descCtrl,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      // Imagen picker
      GestureDetector(
        onTap: onPickImage,
        child: Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: imagenUrl != null ? _kPrimary : _kBorder,
              width: imagenUrl != null ? 2 : 1,
              style: imagenUrl != null ? BorderStyle.solid : BorderStyle.solid,
            ),
          ),
          child: subiendoImagen
              ? const Center(child: CircularProgressIndicator(color: _kPrimary))
              : imagenUrl != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: CachedNetworkImage(
                    imageUrl: imagenUrl!,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.add_photo_alternate_rounded,
                      size: 40,
                      color: _kMuted,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Toca para subir imagen',
                      style: _ts(13, FontWeight.w500, _kMuted),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Recomendado: 1200×400 px',
                      style: _ts(11, FontWeight.w400, _kMuted),
                    ),
                  ],
                ),
        ),
      ),
      if (imagenUrl != null) ...[
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onPickImage,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.edit_rounded, size: 14, color: _kPrimary),
              const SizedBox(width: 4),
              Text(
                'Cambiar imagen',
                style: _ts(12, FontWeight.w600, _kPrimary),
              ),
            ],
          ),
        ),
      ],
      const SizedBox(height: 18),
      _Campo(
        'Título del banner (opcional)',
        tituloCtrl,
        'Ej: ¡Oferta especial de verano!',
      ),
      const SizedBox(height: 14),
      _Campo(
        'Descripción (opcional)',
        descCtrl,
        'Ej: Electricista certificado — 10 años de experiencia',
      ),
    ],
  );
}

class _PerfilDetalle extends StatelessWidget {
  final TextEditingController mensajeCtrl;
  const _PerfilDetalle({required this.mensajeCtrl});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F3FF),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: _kPrimary.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, size: 16, color: _kPrimary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Tu tarjeta de perfil con foto, nombre y categoría se mostrará en el feed. El mensaje es adicional.',
                style: _ts(12, FontWeight.w500, _kPrimary),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 18),
      _Campo(
        'Mensaje personalizado (opcional)',
        mensajeCtrl,
        'Ej: Electricista certificado — Servicio a domicilio 24/7',
        maxLines: 3,
      ),
    ],
  );
}

class _PublicacionDetalle extends StatelessWidget {
  final List<Publicacione> publicaciones;
  final bool loading;
  final Publicacione? selected;
  final ValueChanged<Publicacione> onSelect;
  const _PublicacionDetalle({
    required this.publicaciones,
    required this.loading,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator(color: _kPrimary));
    }
    if (publicaciones.isEmpty) {
      return Center(
        child: Column(
          children: [
            const Icon(Icons.photo_library_outlined, size: 48, color: _kMuted),
            const SizedBox(height: 12),
            Text(
              'No tienes publicaciones aún',
              style: _ts(14, FontWeight.w600, _kMuted),
            ),
            const SizedBox(height: 6),
            Text(
              'Crea una publicación primero desde\ntu perfil.',
              style: _ts(13, FontWeight.w400, _kMuted),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: publicaciones.map((pub) {
        final sel = selected?.id == pub.id;
        return GestureDetector(
          onTap: () => onSelect(pub),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: sel ? _kPrimary.withValues(alpha: 0.06) : Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: sel ? _kPrimary : _kBorder,
                width: sel ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                // Miniatura
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: pub.imagenUrl != null
                      ? CachedNetworkImage(
                          imageUrl: pub.imagenUrl!,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 56,
                          height: 56,
                          color: const Color(0xFFF4F4F5),
                          child: const Icon(
                            Icons.image_outlined,
                            color: _kMuted,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        pub.titulo,
                        style: _ts(13, FontWeight.w700, _kText),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (pub.descripcion != null)
                        Text(
                          pub.descripcion!,
                          style: _ts(11, FontWeight.w400, _kMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: sel ? _kPrimary : Colors.transparent,
                    border: Border.all(
                      color: sel ? _kPrimary : _kBorder,
                      width: 2,
                    ),
                  ),
                  child: sel
                      ? const Icon(
                          Icons.check_rounded,
                          size: 14,
                          color: Colors.white,
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════════
// STEP 4 — Pago
// ══════════════════════════════════════════════════════════════════════════════
class _StepPago extends StatelessWidget {
  final PlanPromocion? plan;
  final String metodo;
  final TextEditingController refCtrl;
  final TextEditingController notasCtrl;
  final bool enviando;
  final ValueChanged<String> onMetodoChange;

  const _StepPago({
    required this.plan,
    required this.metodo,
    required this.refCtrl,
    required this.notasCtrl,
    required this.enviando,
    required this.onMetodoChange,
  });

  @override
  Widget build(BuildContext context) {
    final metodos = [
      ('nequi', 'Nequi', Icons.phone_android_rounded),
      ('transferencia', 'Transferencia', Icons.account_balance_rounded),
      ('efectivo', 'Efectivo', Icons.payments_rounded),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Registra tu pago', style: _ts(20, FontWeight.w700, _kText)),
          const SizedBox(height: 6),
          Text(
            'Realiza el pago y registra la referencia.',
            style: _ts(14, FontWeight.w400, _kMuted),
          ),
          const SizedBox(height: 20),

          // Resumen del plan
          if (plan != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [_kPrimary, _kAccent]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Plan ${plan!.nombre}',
                          style: _ts(15, FontWeight.w700, Colors.white),
                        ),
                        Text(
                          '${plan!.duracionDias} días · ${plan!.precioFormateado}',
                          style: _ts(
                            13,
                            FontWeight.w500,
                            Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(height: 20),

          // Datos de pago
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 16,
                      color: Color(0xFFD97706),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Datos para el pago',
                      style: _ts(13, FontWeight.w700, Color(0xFFD97706)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _FilaInfo('Nequi:', '321 000 0000'),
                _FilaInfo('Banco:', 'Bancolombia — Ahorros'),
                _FilaInfo('Cuenta:', '123-456789-00'),
                _FilaInfo('Titular:', 'OficiosApp SAS'),
                if (plan != null)
                  _FilaInfo('Monto:', plan!.precioFormateado, bold: true),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Método
          Text('Método de pago', style: _ts(13, FontWeight.w600, _kText)),
          const SizedBox(height: 10),
          Row(
            children: metodos.map((m) {
              final (val, label, icon) = m;
              final sel = metodo == val;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onMetodoChange(val),
                  child: Container(
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: sel ? _kPrimary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: sel ? _kPrimary : _kBorder),
                    ),
                    child: Column(
                      children: [
                        Icon(
                          icon,
                          size: 18,
                          color: sel ? Colors.white : _kMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          style: _ts(
                            10,
                            FontWeight.w600,
                            sel ? Colors.white : _kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),

          const SizedBox(height: 18),

          Text(
            'Referencia / Comprobante *',
            style: _ts(13, FontWeight.w600, _kText),
          ),
          const SizedBox(height: 8),
          _Campo(
            'Referencia',
            refCtrl,
            'Nro. de transacción, recibo o comprobante',
          ),

          const SizedBox(height: 14),
          Text('Notas (opcional)', style: _ts(13, FontWeight.w600, _kText)),
          const SizedBox(height: 8),
          _Campo(
            'Notas',
            notasCtrl,
            'Algún detalle adicional del pago…',
            maxLines: 2,
          ),
        ],
      ),
    );
  }
}

class _FilaInfo extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  const _FilaInfo(this.label, this.value, {this.bold = false});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Row(
      children: [
        Text(label, style: _ts(12, FontWeight.w600, _kMuted)),
        const SizedBox(width: 6),
        Text(
          value,
          style: _ts(12, bold ? FontWeight.w800 : FontWeight.w700, _kText),
        ),
      ],
    ),
  );
}

// ── Campo de texto reutilizable ───────────────────────────────────────────────
class _Campo extends StatelessWidget {
  final String label;
  final TextEditingController ctrl;
  final String hint;
  final int maxLines;
  const _Campo(this.label, this.ctrl, this.hint, {this.maxLines = 1});

  @override
  Widget build(BuildContext context) => TextField(
    controller: ctrl,
    maxLines: maxLines,
    style: _ts(14, FontWeight.w500, _kText),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: _ts(13, FontWeight.w400, _kMuted),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: _kPrimary, width: 2),
      ),
    ),
  );
}
