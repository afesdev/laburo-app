import 'dart:math';
import 'package:intl/intl.dart';
import 'package:oficiosapp/data/models/horario.dart';

DateTime parseUtcDate(String iso) {
  final dt = DateTime.tryParse(iso);
  if (dt == null) return DateTime.now();
  if (iso.endsWith('Z')) return dt.toLocal();
  return dt;
}

String formatDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

bool isOpenNow(List<Horario> horarios) {
  final now = DateTime.now();
  final today = now.weekday; // 1=Mon ... 7=Sun
  final h = horarios.cast<Horario?>().firstWhere(
    (h) => h!.diaSemana == today && h.activo,
    orElse: () => null,
  );
  if (h == null) return false;
  try {
    final open = DateFormat('HH:mm').parse(h.horaApertura);
    final close = DateFormat('HH:mm').parse(h.horaCierre);
    final current = DateFormat('HH:mm').parse(DateFormat('HH:mm').format(now));
    return current.isAfter(open) && current.isBefore(close);
  } catch (_) {
    return false;
  }
}

String formatRelativeDate(DateTime? date) {
  if (date == null) return '';
  final now = DateTime.now();
  final diff = now.difference(date);
  if (diff.inDays > 7) return DateFormat('d MMM yyyy').format(date);
  if (diff.inDays > 0) return '${diff.inDays}d';
  if (diff.inHours > 0) return '${diff.inHours}h';
  if (diff.inMinutes > 0) return '${diff.inMinutes}m';
  return 'ahora';
}

const _coberturaDefaultKm = 30.0;

double calcCoverageKm(List<dynamic> ubicaciones) {
  final pts = ubicaciones
      .where((u) => u.latitud != null && u.longitud != null)
      .map((u) => (lat: (u.latitud as num).toDouble(), lng: (u.longitud as num).toDouble()))
      .toList();
  if (pts.length < 2) return _coberturaDefaultKm;
  double maxDist = 0;
  for (var i = 0; i < pts.length; i++) {
    for (var j = i + 1; j < pts.length; j++) {
      final d = haversine(pts[i].lat, pts[i].lng, pts[j].lat, pts[j].lng);
      if (d > maxDist) maxDist = d;
    }
  }
  return maxDist < 1 ? _coberturaDefaultKm : maxDist;
}

double haversine(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371;
  final dLat = _rad(lat2 - lat1);
  final dLng = _rad(lng2 - lng1);
  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_rad(lat1)) * cos(_rad(lat2)) * sin(dLng / 2) * sin(dLng / 2);
  return r * 2 * atan2(sqrt(a), sqrt(1 - a));
}

double _rad(double deg) => deg * pi / 180;
