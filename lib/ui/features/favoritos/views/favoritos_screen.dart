import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:oficiosapp/ui/features/favoritos/view_models/favorito_view_model.dart';
import 'package:oficiosapp/ui/features/auth/view_models/auth_view_model.dart';
import 'package:oficiosapp/ui/features/profesionales/views/profesional_detail_screen.dart';
import 'package:oficiosapp/ui/core/widgets/profesional_card.dart';
import 'package:oficiosapp/ui/core/widgets/loading_widget.dart';

class FavoritosScreen extends StatefulWidget {
  const FavoritosScreen({super.key});

  @override
  State<FavoritosScreen> createState() => _FavoritosScreenState();
}

class _FavoritosScreenState extends State<FavoritosScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = context.read<AuthViewModel>().user;
      if (user != null) context.read<FavoritoViewModel>().load(user.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Mis Favoritos')),
      body: Consumer<FavoritoViewModel>(
        builder: (_, vm, _) {
          if (vm.loading) return LoadingWidget();
          if (vm.items.isEmpty) return Center(child: Text('Sin favoritos aún'));

          return RefreshIndicator(
            onRefresh: () async {
              final user = context.read<AuthViewModel>().user;
              if (user != null) await vm.load(user.id);
            },
            child: ListView.builder(
              itemCount: vm.items.length,
              itemBuilder: (_, i) => ProfesionalCard(
                profesional: vm.items[i],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ProfesionalDetailScreen(profesionalId: vm.items[i].id),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
