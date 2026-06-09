import 'package:oficiosapp/data/models/publicacione.dart';
import 'package:oficiosapp/data/models/profesional.dart';

class PlanPromocion {
  final int id;
  final String nombre;
  final int precio;
  final int duracionDias;
  final int posicionPreferente;
  final int slotsDisponibles;

  const PlanPromocion({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.duracionDias,
    required this.posicionPreferente,
    this.slotsDisponibles = 10,
  });

  factory PlanPromocion.fromJson(Map<String, dynamic> j) => PlanPromocion(
        id: j['id'] as int,
        nombre: j['nombre'] as String,
        precio: j['precio'] as int,
        duracionDias: j['duracion_dias'] as int,
        posicionPreferente: j['posicion_preferente'] as int,
        slotsDisponibles: j['slots_disponibles'] as int? ?? 10,
      );

  String get precioFormateado {
    final f = precio.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    );
    return '\$$f COP';
  }
}

class PromocionBannerData {
  final String imagenUrl;
  final String? titulo;
  final String? descripcion;
  final String urlDestino;

  const PromocionBannerData({
    required this.imagenUrl,
    this.titulo,
    this.descripcion,
    required this.urlDestino,
  });

  factory PromocionBannerData.fromJson(Map<String, dynamic> j) =>
      PromocionBannerData(
        imagenUrl: j['imagen_url'] as String,
        titulo: j['titulo'] as String?,
        descripcion: j['descripcion'] as String?,
        urlDestino: (j['url_destino'] as String?) ?? 'perfil',
      );
}

class PromocionPerfilData {
  final String? mensajePersonalizado;

  const PromocionPerfilData({this.mensajePersonalizado});

  factory PromocionPerfilData.fromJson(Map<String, dynamic> j) =>
      PromocionPerfilData(
        mensajePersonalizado: j['mensaje_personalizado'] as String?,
      );
}

class PromocionPublicacionData {
  final Publicacione publicacion;

  const PromocionPublicacionData({required this.publicacion});

  factory PromocionPublicacionData.fromJson(Map<String, dynamic> j) =>
      PromocionPublicacionData(
        publicacion: Publicacione.fromJson(j['publicacion'] as Map<String, dynamic>),
      );
}

class PagoPromocionData {
  final int id;
  final int monto;
  final String metodoPago;
  final String estado;
  final String? referenciaExterna;

  const PagoPromocionData({
    required this.id,
    required this.monto,
    required this.metodoPago,
    required this.estado,
    this.referenciaExterna,
  });

  factory PagoPromocionData.fromJson(Map<String, dynamic> j) =>
      PagoPromocionData(
        id: j['id'] as int,
        monto: j['monto'] as int,
        metodoPago: j['metodo_pago'] as String,
        estado: j['estado'] as String,
        referenciaExterna: j['referencia_externa'] as String?,
      );
}

class Promocion {
  final int id;
  final String tipo; // 'banner' | 'perfil' | 'publicacion'
  final String estado;
  final PlanPromocion plan;
  final Profesional? profesional; // null cuando el endpoint no lo carga
  final int impresiones;
  final int clics;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final List<PagoPromocionData> pagos;

  // Detalle según tipo
  final PromocionBannerData? banner;
  final PromocionPerfilData? promoPerfil;
  final PromocionPublicacionData? promoPublicacion;

  const Promocion({
    required this.id,
    required this.tipo,
    required this.estado,
    required this.plan,
    this.profesional,
    required this.impresiones,
    required this.clics,
    this.fechaInicio,
    this.fechaFin,
    this.pagos = const [],
    this.banner,
    this.promoPerfil,
    this.promoPublicacion,
  });

  bool get esBanner => tipo == 'banner';
  bool get esPerfil => tipo == 'perfil';
  bool get esPublicacion => tipo == 'publicacion';

  bool get puedeCancelar =>
      estado == 'pendiente_pago' || estado == 'pendiente_aprobacion';
  bool get puedeRegistrarPago => estado == 'pendiente_pago';
  bool get estaActiva => estado == 'activa';

  String get estadoLabel {
    switch (estado) {
      case 'pendiente_pago':
        return 'Pendiente de pago';
      case 'pendiente_aprobacion':
        return 'En revisión';
      case 'activa':
        return 'Activa';
      case 'rechazada':
        return 'Rechazada';
      case 'cancelada':
        return 'Cancelada';
      case 'finalizada':
        return 'Finalizada';
      default:
        return estado;
    }
  }

  String get tipoLabel {
    switch (tipo) {
      case 'banner':
        return 'Banner';
      case 'perfil':
        return 'Perfil';
      case 'publicacion':
        return 'Publicación';
      default:
        return tipo;
    }
  }

  factory Promocion.fromJson(Map<String, dynamic> j) => Promocion(
        id: j['id'] as int,
        tipo: j['tipo'] as String,
        estado: j['estado'] as String,
        plan: PlanPromocion.fromJson(j['plan'] as Map<String, dynamic>),
        profesional: j['profesional'] != null
            ? Profesional.fromJson(j['profesional'] as Map<String, dynamic>)
            : null,
        impresiones: j['impresiones'] as int? ?? 0,
        clics: j['clics'] as int? ?? 0,
        fechaInicio: j['fecha_inicio'] != null
            ? DateTime.tryParse(j['fecha_inicio'] as String)
            : null,
        fechaFin: j['fecha_fin'] != null
            ? DateTime.tryParse(j['fecha_fin'] as String)
            : null,
        pagos: (j['pagos'] as List? ?? [])
            .map((e) => PagoPromocionData.fromJson(e as Map<String, dynamic>))
            .toList(),
        banner: j['banner'] != null
            ? PromocionBannerData.fromJson(j['banner'] as Map<String, dynamic>)
            : null,
        promoPerfil: j['promo_perfil'] != null
            ? PromocionPerfilData.fromJson(j['promo_perfil'] as Map<String, dynamic>)
            : null,
        promoPublicacion: j['promo_publicacion'] != null
            ? PromocionPublicacionData.fromJson(
                j['promo_publicacion'] as Map<String, dynamic>)
            : null,
      );
}
