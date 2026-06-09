import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/profesional.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/core/widgets/loading_widget.dart';

const _kPrimary = Color(0xFF4F46E5);
const _kAccent = Color(0xFF7C3AED);
const _kSurface = Color(0xFFF8F9FC);
const _kBorder = Color(0xFFE4E4E7);
const _kText = Color(0xFF18181B);
const _kMuted = Color(0xFF71717A);
const _kSuccess = Color(0xFF10B981);

TextStyle _ts(double sz, FontWeight w, Color c) =>
    GoogleFonts.plusJakartaSans(fontSize: sz, fontWeight: w, color: c);

class MapNearbyScreen extends StatefulWidget {
  final ProfesionalRepository repo;
  final double lat;
  final double lng;
  const MapNearbyScreen({
    super.key,
    required this.repo,
    required this.lat,
    required this.lng,
  });

  @override
  State<MapNearbyScreen> createState() => _MapNearbyScreenState();
}

const _kRadios = [5, 10, 25, 50, 100];

class _MapNearbyScreenState extends State<MapNearbyScreen>
    with TickerProviderStateMixin {
  List<Profesional> _profs = [];
  bool _loading = true;
  String? _error;
  final _mapCtrl = MapController();
  bool _mapReady = false;
  Profesional? _selected;
  int _radioKm = 25;
  bool _visPanel = false;
  final Map<int, bool> _toggling = {};

  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;
  late final AnimationController _cardCtrl;
  late final Animation<Offset> _cardAnim;

  final DraggableScrollableController _sheetCtrl =
      DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut);

    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );
    _cardAnim = Tween<Offset>(
      begin: const Offset(0, 1.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOutCubic));

    _load();
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _cardCtrl.dispose();
    _sheetCtrl.dispose();
    super.dispose();
  }

  void _onMapReady() {
    _mapReady = true;
    _fitMap();
  }

  void _fitMap() {
    if (!_mapReady || _profs.isEmpty) return;
    final userPos = LatLng(widget.lat, widget.lng);
    final all = <LatLng>[userPos];
    for (final p in _profs) {
      for (final u in p.ubicaciones ?? []) {
        if (u.latitud != null && u.longitud != null) {
          all.add(LatLng(u.latitud!, u.longitud!));
        }
      }
    }
    double north = all.first.latitude, south = all.first.latitude;
    double east = all.first.longitude, west = all.first.longitude;
    for (final pt in all) {
      if (pt.latitude > north) north = pt.latitude;
      if (pt.latitude < south) south = pt.latitude;
      if (pt.longitude > east) east = pt.longitude;
      if (pt.longitude < west) west = pt.longitude;
    }
    _mapCtrl.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(LatLng(south, west), LatLng(north, east)),
        padding: const EdgeInsets.fromLTRB(48, 48, 48, 200),
      ),
    );
  }

  Future<void> _load({int? radioKm}) async {
    final radio = radioKm ?? _radioKm;
    setState(() {
      _loading = true;
      _error   = null;
      _selected = null;
      if (radioKm != null) _radioKm = radioKm;
    });
    try {
      final res = await widget.repo.getNearby(
        lat: widget.lat,
        lng: widget.lng,
        radioKm: radio.toDouble(),
      );
      if (mounted) {
        setState(() {
          _profs   = res.data;
          _loading = false;
        });
      }
      Future.delayed(const Duration(milliseconds: 100), _fitMap);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error   = e.toString();
          _loading = false;
        });
      }
    }
  }

  void _selectProfesional(Profesional? p) {
    setState(() => _selected = p);
    if (p != null) {
      _cardCtrl.forward(from: 0);
      final ub = p.ubicaciones
          ?.where((u) => u.latitud != null && u.longitud != null)
          .firstOrNull;
      if (ub != null && _mapReady) {
        _mapCtrl.move(
          LatLng(ub.latitud! - 0.004, ub.longitud!),
          _mapCtrl.camera.zoom < 13 ? 13 : _mapCtrl.camera.zoom,
        );
      }
    } else {
      _cardCtrl.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSurface,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(),
      body: _loading
          ? const LoadingWidget()
          : _error != null
          ? _errorView()
          : _profs.isEmpty
          ? _emptyView()
          : _mapBody(context),
    );
  }

  PreferredSizeWidget _buildAppBar() => PreferredSize(
    preferredSize: const Size.fromHeight(56),
    child: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [_kPrimary, _kAccent],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
      ),
      child: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 18,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Profesionales cerca',
          style: _ts(17, FontWeight.w700, Colors.white),
        ),
      ),
    ),
  );

  Widget _errorView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.wifi_off_rounded,
              size: 36,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(height: 16),
          Text('Error al cargar', style: _ts(16, FontWeight.w600, _kText)),
          const SizedBox(height: 8),
          Text(
            _error!,
            style: _ts(13, FontWeight.w400, _kMuted),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(backgroundColor: _kPrimary),
          ),
        ],
      ),
    ),
  );

  Widget _emptyView() => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: _kPrimary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_off_rounded,
              size: 40,
              color: _kPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Sin profesionales cerca',
            style: _ts(16, FontWeight.w600, _kText),
          ),
          const SizedBox(height: 8),
          Text(
            'No encontramos profesionales en un radio de $_radioKm km.',
            style: _ts(13, FontWeight.w400, _kMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
  );

  Widget _mapBody(BuildContext context) {
    final userPos = LatLng(widget.lat, widget.lng);

    return Stack(
      children: [
        // ── Mapa ──────────────────────────────────────────────────────────
        Positioned.fill(
          child: FlutterMap(
            mapController: _mapCtrl,
            options: MapOptions(
              initialCenter: userPos,
              initialZoom: 13,
              onTap: (_, _) => _selectProfesional(null),
              onMapReady: _onMapReady,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.oficiosapp.app',
                retinaMode: true,
              ),
              // Radio de búsqueda
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: userPos,
                    radius: _radioKm * 1000.0,
                    useRadiusInMeter: true,
                    color: _kPrimary.withValues(alpha: 0.04),
                    borderColor: _kPrimary.withValues(alpha: 0.2),
                    borderStrokeWidth: 1.5,
                  ),
                ],
              ),
              // Marcadores de profesionales
              MarkerLayer(markers: _buildMarkers(userPos)),
            ],
          ),
        ),

        // ── Selector de radio ─────────────────────────────────────────────
        Positioned(
          top: MediaQuery.of(context).padding.top + 64,
          left: 12,
          right: 12,
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: _kRadios.map((r) {
                  final active = r == _radioKm;
                  return GestureDetector(
                    onTap: () { if (!active) _load(radioKm: r); },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: active ? _kPrimary : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${r} km',
                        style: _ts(
                          12,
                          active ? FontWeight.w700 : FontWeight.w500,
                          active ? Colors.white : _kMuted,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ),

        // ── Botón centrar ─────────────────────────────────────────────────
        Positioned(
          right: 16,
          bottom: _selected != null ? 220 : 280,
          child: _mapButton(
            icon: Icons.my_location_rounded,
            onTap: () {
              _mapCtrl.move(userPos, 13);
              _selectProfesional(null);
            },
          ),
        ),

        // ── Sheet lista ───────────────────────────────────────────────────
        if (_selected == null) _buildListSheet(context),

        // ── Tarjeta profesional seleccionado ──────────────────────────────
        if (_selected != null) _buildSelectedCard(context),

        // ── Panel visibilidad (solo profesionales, cuando no hay selección) ──
        if (_selected == null) _buildVisibilityPanel(context),
      ],
    );
  }

  List<Marker> _buildMarkers(LatLng userPos) {
    final markers = <Marker>[];

    // Marcador "Tú"
    markers.add(
      Marker(
        point: userPos,
        width: 56,
        height: 72,
        child: AnimatedBuilder(
          animation: _pulseAnim,
          builder: (_, child) {
            final scale = 1.0 + _pulseAnim.value * 0.6;
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _kPrimary.withValues(
                        alpha: (1 - _pulseAnim.value) * 0.25,
                      ),
                    ),
                  ),
                ),
                child!,
              ],
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: _kPrimary,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: _kPrimary.withValues(alpha: 0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  'Tú',
                  style: _ts(10, FontWeight.w700, Colors.white),
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _kPrimary,
                  border: Border.all(color: Colors.white, width: 2.5),
                  boxShadow: [
                    BoxShadow(
                      color: _kPrimary.withValues(alpha: 0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );

    for (final p in _profs) {
      final ub = p.ubicaciones
          ?.where((u) => u.latitud != null && u.longitud != null)
          .firstOrNull;
      if (ub == null) continue;
      final isSelected = _selected?.id == p.id;
      markers.add(
        Marker(
          point: LatLng(ub.latitud!, ub.longitud!),
          width: isSelected ? 70 : 52,
          height: isSelected ? 80 : 60,
          child: GestureDetector(
            onTap: () => _selectProfesional(isSelected ? null : p),
            child: AnimatedScale(
              scale: isSelected ? 1.15 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isSelected)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      margin: const EdgeInsets.only(bottom: 4),
                      constraints: const BoxConstraints(maxWidth: 130),
                      decoration: BoxDecoration(
                        color: _kPrimary,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: _kPrimary.withValues(alpha: 0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        p.usuario?.nombreCompleto ?? '',
                        style: _ts(10, FontWeight.w700, Colors.white),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  Container(
                    width: isSelected ? 50 : 40,
                    height: isSelected ? 50 : 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? _kPrimary : Colors.white,
                        width: isSelected ? 3 : 2.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: isSelected
                              ? _kPrimary.withValues(alpha: 0.4)
                              : Colors.black.withValues(alpha: 0.25),
                          blurRadius: isSelected ? 12 : 6,
                          spreadRadius: isSelected ? 2 : 0,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: p.fotoPerfilUrl != null
                        ? CachedNetworkImage(
                            imageUrl: p.fotoPerfilUrl!,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            color: isSelected
                                ? _kPrimary
                                : _kPrimary.withValues(alpha: 0.12),
                            child: Icon(
                              Icons.person_rounded,
                              size: isSelected ? 24 : 20,
                              color: isSelected ? Colors.white : _kPrimary,
                            ),
                          ),
                  ),
                  // Punta triangular
                  CustomPaint(
                    size: const Size(10, 6),
                    painter: _TrianglePainter(
                      color: isSelected ? _kPrimary : Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return markers;
  }

  Widget _mapButton({required IconData icon, required VoidCallback onTap}) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, size: 20, color: _kPrimary),
        ),
      );

  Widget _buildListSheet(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _sheetCtrl,
      initialChildSize: 0.28,
      minChildSize: 0.12,
      maxChildSize: 0.65,
      snap: true,
      snapSizes: const [0.12, 0.28, 0.65],
      builder: (ctx, scrollCtrl) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: _kBorder,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_kPrimary, _kAccent],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.people_alt_rounded,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${_profs.length} profesionales',
                    style: _ts(15, FontWeight.w700, _kText),
                  ),
                  const Spacer(),
                  Text(
                    'Desliza para ver todos',
                    style: _ts(11, FontWeight.w500, _kMuted),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: _kBorder),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                itemCount: _profs.length,
                separatorBuilder: (_, _) =>
                    const Divider(height: 1, color: _kBorder),
                itemBuilder: (context, i) {
                  final p = _profs[i];
                  final ub = p.ubicaciones
                      ?.where((u) => u.latitud != null && u.longitud != null)
                      .firstOrNull;
                  final dist = ub != null
                      ? _calcDistance(
                          widget.lat,
                          widget.lng,
                          ub.latitud!,
                          ub.longitud!,
                        )
                      : 0.0;
                  return _profTile(context, p, dist);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedCard(BuildContext context) {
    final p = _selected!;
    final ub = p.ubicaciones
        ?.where((u) => u.latitud != null && u.longitud != null)
        .firstOrNull;
    final dist = ub != null
        ? _calcDistance(widget.lat, widget.lng, ub.latitud!, ub.longitud!)
        : 0.0;

    return Positioned(
      left: 16,
      right: 16,
      bottom: 24,
      child: SlideTransition(
        position: _cardAnim,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Barra superior
              Container(
                height: 4,
                margin: const EdgeInsets.fromLTRB(60, 10, 60, 0),
                decoration: BoxDecoration(
                  color: _kBorder,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _kPrimary, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: _kPrimary.withValues(alpha: 0.25),
                            blurRadius: 10,
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: p.fotoPerfilUrl != null
                          ? CachedNetworkImage(
                              imageUrl: p.fotoPerfilUrl!,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              color: _kPrimary.withValues(alpha: 0.12),
                              child: const Icon(
                                Icons.person_rounded,
                                color: _kPrimary,
                                size: 30,
                              ),
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.usuario?.nombreCompleto ?? '',
                            style: _ts(15, FontWeight.w700, _kText),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: _kSuccess,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  p.categoria?.nombre ?? '',
                                  style: _ts(12, FontWeight.w500, _kMuted),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_rounded,
                                size: 13,
                                color: _kMuted,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                '${dist.toStringAsFixed(1)} km de distancia',
                                style: _ts(12, FontWeight.w600, _kPrimary),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Botón cerrar
                    GestureDetector(
                      onTap: () => _selectProfesional(null),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: _kSurface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: _kMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Botón ver perfil
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [_kPrimary, _kAccent],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: _kPrimary.withValues(alpha: 0.35),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                      label: Text(
                        'Ver perfil completo',
                        style: _ts(14, FontWeight.w700, Colors.white),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                ProfesionalDetailScreen(profesionalId: p.id),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVisibilityPanel(BuildContext context) {
    final authVm = context.watch<AuthViewModel>();
    final prof   = authVm.user?.profesional;
    if (prof == null) return const SizedBox.shrink();

    final ubicaciones = prof.ubicaciones ?? [];
    if (ubicaciones.isEmpty) return const SizedBox.shrink();

    return Positioned(
      right: 16,
      left: _visPanel ? 16 : null,
      bottom: 340,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        transitionBuilder: (child, anim) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.3),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
          child: FadeTransition(opacity: anim, child: child),
        ),
        child: _visPanel
            // ── Panel expandido ───────────────────────────────────────────
            ? Container(
                key: const ValueKey('expanded'),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header del panel
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
                      child: Row(
                        children: [
                          Container(
                            width: 30, height: 30,
                            decoration: BoxDecoration(
                              color: _kPrimary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.visibility_rounded, size: 16, color: _kPrimary),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Mi visibilidad en el mapa',
                              style: _ts(14, FontWeight.w700, _kText),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded, size: 18, color: _kMuted),
                            onPressed: () => setState(() => _visPanel = false),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: _kBorder),
                    // Lista de ubicaciones
                    ...ubicaciones.map((ub) {
                      final isToggling = _toggling[ub.id] == true;
                      return ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                        leading: Container(
                          width: 34, height: 34,
                          decoration: BoxDecoration(
                            color: ub.visibleEnMapa
                                ? _kSuccess.withValues(alpha: 0.1)
                                : _kBorder,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            ub.visibleEnMapa
                                ? Icons.location_on_rounded
                                : Icons.location_off_rounded,
                            size: 18,
                            color: ub.visibleEnMapa ? _kSuccess : _kMuted,
                          ),
                        ),
                        title: Text(
                          ub.direccion,
                          style: _ts(13, FontWeight.w600, _kText),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          ub.ciudad,
                          style: _ts(11, FontWeight.w400, _kMuted),
                        ),
                        trailing: isToggling
                            ? const SizedBox(
                                width: 24, height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: _kPrimary,
                                ),
                              )
                            : GestureDetector(
                                onTap: () async {
                                  setState(() => _toggling[ub.id] = true);
                                  final ok = await context
                                      .read<AuthViewModel>()
                                      .toggleVisibilidadUbicacion(ub.id, !ub.visibleEnMapa);
                                  if (ok) _load();
                                  if (mounted) setState(() => _toggling.remove(ub.id));
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 46,
                                  height: 26,
                                  padding: const EdgeInsets.all(3),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    color: ub.visibleEnMapa ? _kSuccess : const Color(0xFFD1D5DB),
                                  ),
                                  child: AnimatedAlign(
                                    duration: const Duration(milliseconds: 200),
                                    alignment: ub.visibleEnMapa
                                        ? Alignment.centerRight
                                        : Alignment.centerLeft,
                                    child: Container(
                                      width: 20, height: 20,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      );
                    }),
                    // Nota informativa
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                      child: Text(
                        'Las ubicaciones ocultas no aparecen en el mapa público.',
                        style: _ts(11, FontWeight.w400, _kMuted),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              )
            // ── Botón flotante colapsado ──────────────────────────────────
            : Align(
                key: const ValueKey('collapsed'),
                alignment: Alignment.bottomRight,
                child: GestureDetector(
                  onTap: () => setState(() => _visPanel = true),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          ubicaciones.any((u) => u.visibleEnMapa)
                              ? Icons.visibility_rounded
                              : Icons.visibility_off_rounded,
                          size: 16,
                          color: ubicaciones.any((u) => u.visibleEnMapa)
                              ? _kSuccess
                              : _kMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Mi visibilidad',
                          style: _ts(12, FontWeight.w700, _kText),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  Widget _profTile(BuildContext context, Profesional p, double distKm) {
    final isSelected = _selected?.id == p.id;
    return InkWell(
      onTap: () {
        _selectProfesional(p);
        _sheetCtrl.animateTo(
          0.12,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? _kPrimary.withValues(alpha: 0.04)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected ? _kPrimary : _kBorder,
                  width: 1.5,
                ),
                color: _kPrimary.withValues(alpha: 0.06),
              ),
              clipBehavior: Clip.antiAlias,
              child: p.fotoPerfilUrl != null
                  ? CachedNetworkImage(
                      imageUrl: p.fotoPerfilUrl!,
                      fit: BoxFit.cover,
                    )
                  : Icon(Icons.person_rounded, color: _kPrimary, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.usuario?.nombreCompleto ?? '',
                    style: _ts(14, FontWeight.w600, _kText),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    p.categoria?.nombre ?? '',
                    style: _ts(12, FontWeight.w500, _kMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [_kPrimary, _kAccent],
                    ),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${distKm.toStringAsFixed(1)} km',
                    style: _ts(11, FontWeight.w700, Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  double _calcDistance(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371;
    final dLat = _toRad(lat2 - lat1);
    final dLng = _toRad(lng2 - lng1);
    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) * cos(_toRad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  double _toRad(double deg) => deg * pi / 180;
}

// ── Triángulo punta del marcador ───────────────────────────────────────────
class _TrianglePainter extends CustomPainter {
  final Color color;
  const _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = ui.Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TrianglePainter old) => old.color != color;
}
