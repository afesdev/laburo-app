import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/models/usuario.dart';
import 'package:oficiosapp/data/repositories/usuario_repository.dart';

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

class AdminUsuariosScreen extends StatefulWidget {
  const AdminUsuariosScreen({super.key});

  @override
  State<AdminUsuariosScreen> createState() => _AdminUsuariosScreenState();
}

class _AdminUsuariosScreenState extends State<AdminUsuariosScreen> {
  List<Usuario>? _todos;
  List<Usuario> _filtrados = [];
  bool _loading = true;
  String? _error;
  final _searchCtrl = TextEditingController();
  String _filtroRol = 'todos';

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_filtrar);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final items = await context.read<UsuarioRepository>().listar();
      if (mounted) {
        setState(() { _todos = items; _loading = false; });
        _filtrar();
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  void _filtrar() {
    if (_todos == null) return;
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtrados = _todos!.where((u) {
        final matchRol = _filtroRol == 'todos' || u.rol == _filtroRol;
        final matchQ = q.isEmpty ||
            u.nombreCompleto.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q);
        return matchRol && matchQ;
      }).toList();
    });
  }

  Future<void> _eliminar(Usuario u) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Eliminar usuario', style: _ts(17, FontWeight.w700, _kText)),
        content: Text(
          '¿Seguro que deseas eliminar a "${u.nombreCompleto}"? Esta acción no se puede deshacer.',
          style: _ts(14, FontWeight.w400, _kMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancelar', style: _ts(14, FontWeight.w500, _kMuted)),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: _kRed),
            child: Text('Eliminar', style: _ts(14, FontWeight.w600, Colors.white)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await context.read<UsuarioRepository>().eliminar(u.id);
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
        title: Text('Usuarios', style: _ts(18, FontWeight.w700, _kText)),
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded, color: _kMuted), onPressed: _load),
        ],
      ),
      body: Column(
        children: [
          // Barra de búsqueda y filtro de rol
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchCtrl,
                  decoration: InputDecoration(
                    hintText: 'Buscar por nombre o email...',
                    hintStyle: _ts(13, FontWeight.w400, _kMuted),
                    prefixIcon: const Icon(Icons.search_rounded, color: _kMuted, size: 20),
                    filled: true,
                    fillColor: _kBg,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _kBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: _kBorder),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final (rol, label) in [
                        ('todos', 'Todos'),
                        ('cliente', 'Clientes'),
                        ('profesional', 'Profesionales'),
                        ('admin', 'Admins'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(label, style: _ts(12, FontWeight.w500,
                                _filtroRol == rol ? _kPrimary : _kMuted)),
                            selected: _filtroRol == rol,
                            onSelected: (_) { setState(() => _filtroRol = rol); _filtrar(); },
                            selectedColor: _kPrimary.withValues(alpha: 0.12),
                            checkmarkColor: _kPrimary,
                            side: BorderSide(color: _filtroRol == rol ? _kPrimary : _kBorder),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Contador
          if (_todos != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
              child: Row(
                children: [
                  Text('${_filtrados.length} usuario${_filtrados.length == 1 ? '' : 's'}',
                      style: _ts(13, FontWeight.w500, _kMuted)),
                ],
              ),
            ),
          // Lista
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, size: 48, color: _kRed),
                            const SizedBox(height: 12),
                            Text(_error!, style: _ts(13, FontWeight.w400, _kMuted)),
                            const SizedBox(height: 12),
                            FilledButton(onPressed: _load, child: const Text('Reintentar')),
                          ],
                        ),
                      )
                    : _filtrados.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 64, height: 64,
                                  decoration: BoxDecoration(
                                    color: _kPrimTint,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Icon(Icons.people_rounded, size: 32, color: _kPrimary),
                                ),
                                const SizedBox(height: 16),
                                Text('Sin resultados', style: _ts(16, FontWeight.w600, _kText)),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _load,
                            child: ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: _filtrados.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 10),
                              itemBuilder: (_, i) => _UsuarioCard(
                                usuario: _filtrados[i],
                                onEliminar: () => _eliminar(_filtrados[i]),
                              ),
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

class _UsuarioCard extends StatelessWidget {
  final Usuario usuario;
  final VoidCallback onEliminar;

  const _UsuarioCard({required this.usuario, required this.onEliminar});

  @override
  Widget build(BuildContext context) {
    final (rolColor, rolLabel) = switch (usuario.rol) {
      'admin' => (_kRed, 'Admin'),
      'profesional' => (_kPrimary, 'Profesional'),
      _ => (_kGreen, 'Cliente'),
    };

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: _kBorder),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: rolColor.withValues(alpha: 0.15),
          backgroundImage: usuario.fotoPerfilUrl != null
              ? NetworkImage(usuario.fotoPerfilUrl!)
              : null,
          child: usuario.fotoPerfilUrl == null
              ? Text(
                  usuario.nombreCompleto.isNotEmpty
                      ? usuario.nombreCompleto[0].toUpperCase()
                      : '?',
                  style: _ts(16, FontWeight.w700, rolColor),
                )
              : null,
        ),
        title: Text(usuario.nombreCompleto, style: _ts(14, FontWeight.w600, _kText)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(usuario.email, style: _ts(12, FontWeight.w400, _kMuted)),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: rolColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(rolLabel, style: _ts(11, FontWeight.w600, rolColor)),
                ),
                if (usuario.profesional != null) ...[
                  const SizedBox(width: 6),
                  const Icon(Icons.work_rounded, size: 13, color: _kMuted),
                ],
              ],
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: _kRed, size: 20),
          onPressed: onEliminar,
          tooltip: 'Eliminar usuario',
        ),
      ),
    );
  }
}
