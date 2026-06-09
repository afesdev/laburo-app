import 'package:flutter/material.dart';

/// Mapea cada categoría a un IconData y un Color de acento.
/// El lookup es por palabras clave dentro del nombre (case-insensitive),
/// por lo que funciona aunque se agreguen categorías nuevas con nombres similares.
class CategoriaIcons {
  CategoriaIcons._();

  static const _fallbackIcon  = Icons.work_rounded;
  static const _fallbackColor = Color(0xFF4F46E5);

  static const _map = <String, _CatStyle>{
    'plom':        _CatStyle(Icons.plumbing,              Color(0xFF2563EB)),
    'fontaner':    _CatStyle(Icons.plumbing,              Color(0xFF2563EB)),
    'carpint':     _CatStyle(Icons.handyman,              Color(0xFFD97706)),
    'electric':    _CatStyle(Icons.electrical_services,   Color(0xFFEAB308)),
    'pint':        _CatStyle(Icons.format_paint_rounded,  Color(0xFFEC4899)),
    'médico':      _CatStyle(Icons.medical_services,      Color(0xFFEF4444)),
    'medico':      _CatStyle(Icons.medical_services,      Color(0xFFEF4444)),
    'mecán':       _CatStyle(Icons.car_repair,            Color(0xFF64748B)),
    'mecan':       _CatStyle(Icons.car_repair,            Color(0xFF64748B)),
    'automotr':    _CatStyle(Icons.car_repair,            Color(0xFF64748B)),
    'cerrajer':    _CatStyle(Icons.lock_rounded,          Color(0xFF475569)),
    'jardiner':    _CatStyle(Icons.yard_rounded,          Color(0xFF10B981)),
    'paisaj':      _CatStyle(Icons.yard_rounded,          Color(0xFF10B981)),
    'abogad':      _CatStyle(Icons.gavel_rounded,         Color(0xFF4F46E5)),
    'contad':      _CatStyle(Icons.calculate_rounded,     Color(0xFF14B8A6)),
    'fiscal':      _CatStyle(Icons.calculate_rounded,     Color(0xFF14B8A6)),
    'arquitect':   _CatStyle(Icons.architecture,          Color(0xFF06B6D4)),
    'refriger':    _CatStyle(Icons.ac_unit_rounded,       Color(0xFF3B82F6)),
    'aire':        _CatStyle(Icons.ac_unit_rounded,       Color(0xFF3B82F6)),
    'hvac':        _CatStyle(Icons.ac_unit_rounded,       Color(0xFF3B82F6)),
    'barbeR':      _CatStyle(Icons.content_cut_rounded,   Color(0xFF8B5CF6)),
    'barber':      _CatStyle(Icons.content_cut_rounded,   Color(0xFF8B5CF6)),
    'estilista':   _CatStyle(Icons.content_cut_rounded,   Color(0xFF8B5CF6)),
    'chef':        _CatStyle(Icons.restaurant_rounded,    Color(0xFFF97316)),
    'cociner':     _CatStyle(Icons.restaurant_rounded,    Color(0xFFF97316)),
    'electrodom':  _CatStyle(Icons.home_repair_service_rounded, Color(0xFF059669)),
    'reparac':     _CatStyle(Icons.home_repair_service_rounded, Color(0xFF059669)),
    'técnico':     _CatStyle(Icons.build_rounded,         Color(0xFF0EA5E9)),
    'tecnico':     _CatStyle(Icons.build_rounded,         Color(0xFF0EA5E9)),
    'limpieza':    _CatStyle(Icons.cleaning_services_rounded, Color(0xFF06B6D4)),
    'mudanza':     _CatStyle(Icons.local_shipping_rounded, Color(0xFFF59E0B)),
    'diseñ':       _CatStyle(Icons.design_services_rounded, Color(0xFFEC4899)),
    'diseñador':   _CatStyle(Icons.design_services_rounded, Color(0xFFEC4899)),
    'fotógraf':    _CatStyle(Icons.camera_alt_rounded,    Color(0xFF6366F1)),
    'fotograf':    _CatStyle(Icons.camera_alt_rounded,    Color(0xFF6366F1)),
    'psicólog':    _CatStyle(Icons.psychology_rounded,    Color(0xFF8B5CF6)),
    'psicolog':    _CatStyle(Icons.psychology_rounded,    Color(0xFF8B5CF6)),
    'nutricion':   _CatStyle(Icons.spa_rounded,           Color(0xFF10B981)),
    'entrenad':    _CatStyle(Icons.fitness_center_rounded, Color(0xFFEF4444)),
    'tutor':       _CatStyle(Icons.school_rounded,        Color(0xFF2563EB)),
    'profesor':    _CatStyle(Icons.school_rounded,        Color(0xFF2563EB)),
    'ceramic':     _CatStyle(Icons.grid_4x4_rounded,      Color(0xFFD97706)),
    'soldad':      _CatStyle(Icons.hardware_rounded,      Color(0xFF64748B)),
    'herreria':    _CatStyle(Icons.hardware_rounded,      Color(0xFF64748B)),
    'seguridad':   _CatStyle(Icons.security_rounded,      Color(0xFF475569)),
  };

  static _CatStyle _lookup(String nombre) {
    final lower = nombre.toLowerCase();
    for (final entry in _map.entries) {
      if (lower.contains(entry.key.toLowerCase())) return entry.value;
    }
    return const _CatStyle(_fallbackIcon, _fallbackColor);
  }

  static IconData getIcon(String nombre) => _lookup(nombre).icon;
  static Color   getColor(String nombre) => _lookup(nombre).color;
}

class _CatStyle {
  final IconData icon;
  final Color color;
  const _CatStyle(this.icon, this.color);
}
