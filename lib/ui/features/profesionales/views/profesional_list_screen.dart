import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/data/repositories/profesional_repository.dart';
import 'package:oficiosapp/ui/features/profesionales/view_models/profesional_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/core/widgets/profesional_card.dart';

const _c0    = Color(0xFF4F6EF7);
const _c2    = Color(0xFFEEF2FF);
const _cBg   = Color(0xFFF4F6FB);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub  = Color(0xFF6B7280);

TextStyle _t(double sz, FontWeight w, Color c, {double? ls}) =>
    GoogleFonts.plusJakartaSans(
        fontSize: sz, fontWeight: w, color: c, letterSpacing: ls);

class ProfesionalListScreen extends StatefulWidget {
  const ProfesionalListScreen({
    super.key,
    this.ciudad,
    this.categoriaId,
    this.titulo,
  });

  final String? ciudad;
  final int? categoriaId;
  final String? titulo;

  @override
  State<ProfesionalListScreen> createState() =>
      _ProfesionalListScreenState();
}

class _ProfesionalListScreenState
    extends State<ProfesionalListScreen> {
  final _scrollCtrl = ScrollController();
  late final ProfesionalListViewModel _vm;

  @override
  void initState() {
    super.initState();
    _vm = ProfesionalListViewModel(context.read<ProfesionalRepository>())
      ..setFilters(
          q: widget.titulo,
          ciudad: widget.ciudad,
          categoriaId: widget.categoriaId)
      ..load();
    _scrollCtrl.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
        _scrollCtrl.position.maxScrollExtent - 300) {
      _vm.loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final title =
        widget.titulo ?? widget.ciudad ?? 'Profesionales';

    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: _cBg,
        appBar: AppBar(
          backgroundColor: _cSurf,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded,
                size: 18, color: _cText),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(title,
              style: _t(18, FontWeight.w800, _cText, ls: -0.3)),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(1),
            child: Container(height: 1, color: _cBord),
          ),
        ),
        body: Consumer<ProfesionalListViewModel>(
          builder: (context, vm, child) {
            // ── Loading ────────────────────────────────────────────────
            if (vm.loading) {
              return ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 16),
                itemCount: 5,
                separatorBuilder: (context, i) =>
                    const SizedBox(height: 0),
                itemBuilder: (context, i) => _SkeletonCard(),
              );
            }

            // ── Error ─────────────────────────────────────────────────
            if (vm.error != null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64, height: 64,
                          decoration: BoxDecoration(
                              color: _c2,
                              borderRadius:
                                  BorderRadius.circular(18)),
                          child: const Icon(
                              Icons.wifi_off_rounded,
                              color: _c0, size: 30),
                        ),
                        const SizedBox(height: 16),
                        Text('Error al cargar',
                            style: _t(
                                16, FontWeight.w700, _cText)),
                        const SizedBox(height: 6),
                        Text(vm.error!,
                            style: _t(
                                13, FontWeight.w400, _cSub),
                            textAlign: TextAlign.center),
                        const SizedBox(height: 20),
                        _ActionBtn(
                            label: 'Reintentar',
                            onTap: vm.load),
                      ]),
                ),
              );
            }

            // ── Vacío ─────────────────────────────────────────────────
            if (vm.items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 72, height: 72,
                          decoration: BoxDecoration(
                              color: _c2,
                              borderRadius:
                                  BorderRadius.circular(20)),
                          child: const Icon(
                              Icons.person_search_rounded,
                              color: _c0, size: 36),
                        ),
                        const SizedBox(height: 16),
                        Text('Sin profesionales',
                            style: _t(
                                16, FontWeight.w700, _cText)),
                        const SizedBox(height: 6),
                        Text(
                            'No encontramos profesionales\npara esta búsqueda',
                            style: _t(
                                13, FontWeight.w400, _cSub),
                            textAlign: TextAlign.center),
                      ]),
                ),
              );
            }

            // ── Lista ─────────────────────────────────────────────────
            return RefreshIndicator(
              onRefresh: vm.load,
              color: _c0,
              child: ListView.builder(
                controller: _scrollCtrl,
                padding: const EdgeInsets.symmetric(vertical: 12),
                itemCount:
                    vm.items.length + (vm.hasMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == vm.items.length) {
                    return const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: _c0)),
                    );
                  }
                  final prof = vm.items[i];
                  return ProfesionalCard(
                    profesional: prof,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfesionalDetailScreen(
                            profesionalId: prof.id),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

// ─── Skeleton ─────────────────────────────────────────────────────────────────
class _SkeletonCard extends StatefulWidget {
  @override
  State<_SkeletonCard> createState() => _SkeletonCardState();
}

class _SkeletonCardState extends State<_SkeletonCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, child) => Opacity(
        opacity: _anim.value,
        child: Container(
          margin:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: _cSurf,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _cBord)),
          child: Row(children: [
            Container(
                width: 62, height: 62,
                decoration: BoxDecoration(
                    color: _cBord,
                    borderRadius: BorderRadius.circular(14))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                        height: 14, width: 130,
                        decoration: BoxDecoration(
                            color: _cBord,
                            borderRadius: BorderRadius.circular(7))),
                    const SizedBox(height: 8),
                    Container(
                        height: 11, width: 80,
                        decoration: BoxDecoration(
                            color: _cBord,
                            borderRadius: BorderRadius.circular(6))),
                    const SizedBox(height: 8),
                    Container(
                        height: 11, width: 110,
                        decoration: BoxDecoration(
                            color: _cBord,
                            borderRadius: BorderRadius.circular(6))),
                  ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  const _ActionBtn({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: 28, vertical: 12),
          decoration: BoxDecoration(
              color: _c0,
              borderRadius: BorderRadius.circular(12)),
          child: Text(label,
              style: _t(14, FontWeight.w700, Colors.white)),
        ),
      );
}
