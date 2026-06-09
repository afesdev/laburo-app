import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:oficiosapp/data/models/categoria.dart';
import 'package:oficiosapp/data/repositories/publicacione_repository.dart';
import 'package:oficiosapp/ui/features/home/view_models/publicacione_feed_view_model.dart';
import 'package:oficiosapp/ui/core/widgets/pinterest_publicacion_card.dart';
import 'package:oficiosapp/ui/features/publicaciones/views/publicacione_detail_screen.dart';

const _c0 = Color(0xFF4F6EF7);
const _cBg = Color(0xFFF4F6FB);
const _cSurf = Color(0xFFFFFFFF);
const _cBord = Color(0xFFE4E8F4);
const _cText = Color(0xFF1A1D2E);
const _cSub = Color(0xFF6B7280);
const _c2 = Color(0xFFEEF2FF);

TextStyle _t(double sz, FontWeight w, Color c, {double? ls}) =>
    GoogleFonts.plusJakartaSans(
      fontSize: sz,
      fontWeight: w,
      color: c,
      letterSpacing: ls,
    );

class PublicacionesByCategoryScreen extends StatefulWidget {
  final Categoria categoria;

  const PublicacionesByCategoryScreen({super.key, required this.categoria});

  @override
  State<PublicacionesByCategoryScreen> createState() =>
      _PublicacionesByCategoryScreenState();
}

class _PublicacionesByCategoryScreenState
    extends State<PublicacionesByCategoryScreen> {
  late final PublicacioneFeedViewModel _vm;
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _vm = PublicacioneFeedViewModel(context.read<PublicacioneRepository>());
    _vm.load(categoriaId: widget.categoria.id);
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
      _vm.loadMore(categoriaId: widget.categoria.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _vm,
      child: Scaffold(
        backgroundColor: _cBg,
        appBar: AppBar(
          backgroundColor: _cSurf,
          elevation: 0.5,
          surfaceTintColor: Colors.transparent,
          centerTitle: true,
          title: Text(
            widget.categoria.nombre,
            style: _t(18, FontWeight.w800, _cText, ls: -0.5),
          ),
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new_rounded,
              color: _cText,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: Consumer<PublicacioneFeedViewModel>(
          builder: (context, vm, child) {
            if (vm.loading) {
              return const Center(child: CircularProgressIndicator(color: _c0));
            }

            if (vm.error != null) {
              return _ErrorState(
                error: vm.error!,
                onRetry: () => vm.load(categoriaId: widget.categoria.id),
              );
            }

            if (vm.items.isEmpty) {
              return const _EmptyState();
            }

            return RefreshIndicator(
              color: _c0,
              onRefresh: () => vm.load(categoriaId: widget.categoria.id),
              child: MasonryGridView.count(
                controller: _scrollCtrl,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 20,
                ),
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                itemCount: vm.items.length + (vm.loadingMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i == vm.items.length) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(
                        child: CircularProgressIndicator(color: _c0),
                      ),
                    );
                  }

                  final pub = vm.items[i];
                  return PinterestPublicacionCard(
                    pub: pub,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PublicacioneDetailScreen(
                          publicacioneId: pub.id,
                          initialData: pub,
                        ),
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

class _ErrorState extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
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
              'Error al cargar publicaciones',
              style: _t(16, FontWeight.w700, _cText),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: _t(13, FontWeight.w400, _cSub),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: _c2,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.photo_library_outlined,
                color: _c0,
                size: 40,
              ),
            ),
            const SizedBox(height: 16),
            Text('Sin publicaciones', style: _t(16, FontWeight.w700, _cText)),
            const SizedBox(height: 8),
            Text(
              'No hay trabajos publicados en esta categoría todavía.',
              textAlign: TextAlign.center,
              style: _t(13, FontWeight.w400, _cSub),
            ),
          ],
        ),
      ),
    );
  }
}
