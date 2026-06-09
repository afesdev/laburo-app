import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:oficiosapp/data/models/servicio.dart';
import 'package:oficiosapp/data/models/precio_referencial.dart';
import 'package:google_fonts/google_fonts.dart';

const _c0 = Color(0xFF4F6EF7);
const _cBg = Color(0xFFF4F6FB);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);

TextStyle _t(double sz, FontWeight w, Color c, {double? h}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      height: h,
    );

class ServiciosList extends StatelessWidget {
  final List<Servicio> servicios;
  final bool isOwner;
  final Function(int)? onDelete;
  final Function(Servicio)? onEdit;

  const ServiciosList({
    super.key,
    required this.servicios,
    this.isOwner = false,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    if (servicios.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _cSurf,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _cBord),
        ),
        child: Column(
          children: [
            Icon(
              Icons.work_outline_rounded,
              size: 40,
              color: _cSub.withOpacity(0.3),
            ),
            const SizedBox(height: 12),
            Text(
              'No hay servicios registrados',
              style: _t(14, FontWeight.w500, _cSub),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: servicios.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final s = servicios[index];
        return _ServicioCard(
          servicio: s,
          isOwner: isOwner,
          onDelete: onDelete != null ? () => onDelete!(s.id) : null,
          onEdit: onEdit != null ? () => onEdit!(s) : null,
        );
      },
    );
  }
}

class _ServicioCard extends StatelessWidget {
  final Servicio servicio;
  final bool isOwner;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const _ServicioCard({
    required this.servicio,
    required this.isOwner,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final hasPrice = servicio.precios.isNotEmpty;
    final firstPrice = hasPrice ? servicio.precios.first : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _cSurf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _cBord),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      servicio.nombre,
                      style: _t(16, FontWeight.w800, _cText),
                    ),
                    if (servicio.descripcion != null &&
                        servicio.descripcion!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          servicio.descripcion!,
                          style: _t(14, FontWeight.w400, _cSub, h: 1.4),
                        ),
                      ),
                  ],
                ),
              ),
              if (isOwner) ...[
                IconButton(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, color: _c0, size: 20),
                  visualDensity: VisualDensity.compact,
                ),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.redAccent,
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
          if (hasPrice) ...[
            const SizedBox(height: 16),
            const Divider(color: _cBord, height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.payments_outlined, size: 16, color: _c0),
                    const SizedBox(width: 8),
                    Text(
                      _formatPrice(firstPrice!),
                      style: _t(15, FontWeight.w700, _c0),
                    ),
                  ],
                ),
                if (servicio.duracionEstimadaMin != null)
                  Row(
                    children: [
                      const Icon(Icons.timer_outlined, size: 16, color: _cSub),
                      const SizedBox(width: 6),
                      Text(
                        _formatDuration(servicio.duracionEstimadaMin),
                        style: _t(13, FontWeight.w600, _cSub),
                      ),
                    ],
                  ),
              ],
            ),
            if (firstPrice.descripcionPrecio != null &&
                firstPrice.descripcionPrecio!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.info_outlined, size: 14, color: _cSub),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      firstPrice.descripcionPrecio!,
                      style: _t(12, FontWeight.w500, _cSub),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }

  String _formatPrice(PrecioReferencial p) {
    final fmt = NumberFormat('#,##0', 'es_CO');
    final min = fmt.format(p.precioMin);
    if (p.precioMax != null && p.precioMax! > p.precioMin) {
      final max = fmt.format(p.precioMax!);
      return '\$ $min - \$ $max ${p.moneda}';
    }
    return '\$ $min ${p.moneda}';
  }

  String _formatDuration(int? minutes) {
    if (minutes == null || minutes <= 0) return '';
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (h > 0 && m > 0) return '${h}h ${m}min';
    if (h > 0) return '${h}h';
    return '${m}min';
  }
}
