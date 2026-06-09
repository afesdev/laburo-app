import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'package:firebase_core/firebase_core.dart';
import 'data/services/api_service.dart';
import 'data/services/fcm_service.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/categoria_repository.dart';
import 'data/repositories/profesional_repository.dart';
import 'data/repositories/publicacione_repository.dart';
import 'data/repositories/favorito_repository.dart';
import 'data/repositories/like_repository.dart';
import 'data/repositories/resena_repository.dart';
import 'data/repositories/denuncia_repository.dart';
import 'data/repositories/promocion_repository.dart';
import 'data/repositories/verificacion_repository.dart';
import 'ui/features/auth/view_models/auth_view_model.dart';
import 'ui/features/publicaciones/view_models/like_view_model.dart';
import 'ui/features/promociones/view_models/promocion_view_model.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/home/view_models/publicacione_feed_view_model.dart';
import 'ui/features/favoritos/view_models/favorito_view_model.dart';
import 'ui/core/theme.dart';
import 'ui/features/home/views/home_screen.dart';
import 'ui/features/auth/views/reset_password_screen.dart';
import 'ui/features/promociones/views/mis_promociones_screen.dart';
import 'ui/features/perfil/views/perfil_screen.dart';
import 'ui/features/admin/views/admin_home_screen.dart';
import 'data/repositories/usuario_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase solo disponible en Android/iOS — no en Windows/Linux/macOS desktop
  if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS)) {
    try {
      await Firebase.initializeApp();
      await FcmService.initLocal();
    } catch (e) {
      debugPrint('[Firebase] No se pudo inicializar: $e');
    }
  }

  runApp(OficiosApp());
}

class OficiosApp extends StatefulWidget {
  const OficiosApp({super.key});

  @override
  State<OficiosApp> createState() => _OficiosAppState();
}

class _OficiosAppState extends State<OficiosApp> {
  final _api = ApiService();
  final _navigatorKey = GlobalKey<NavigatorState>();
  late final AppLinks _appLinks;

  @override
  void initState() {
    super.initState();
    _initDeepLinks();
    _initFcmNavigation();
  }

  // ── Deep links (reset de contraseña, etc.) ────────────────────────────────
  void _initDeepLinks() {
    _appLinks = AppLinks();
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) _handleDeepLink(uri);
    });
    _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });
  }

  void _handleDeepLink(Uri uri) {
    if (uri.host == 'reset-password') {
      final token = uri.queryParameters['token'];
      if (token != null && token.isNotEmpty) {
        _navigatorKey.currentState?.push(
          MaterialPageRoute(
            builder: (_) => ResetPasswordScreen(initialToken: token),
          ),
        );
      }
    }
  }

  // ── Navegación desde notificaciones FCM ───────────────────────────────────
  void _initFcmNavigation() {
    FcmService.onNotificationTap = (tipo, id) {
      // Según el tipo de notificación, navega a la pantalla correcta
      switch (tipo) {
        case 'promocion_aprobada':
        case 'promocion_rechazada':
          _navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => const MisPromocionesScreen()),
          );
        case 'verificacion':
        case 'nueva_resena':
        case 'denuncia_resuelta':
          _navigatorKey.currentState?.push(
            MaterialPageRoute(builder: (_) => const PerfilScreen()),
          );
        default:
          break;
      }
    };
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: _api),

        Provider<AuthRepository>(create: (_) => AuthRepository(_api)),
        Provider<CategoriaRepository>(create: (_) => CategoriaRepository(_api)),
        Provider<ProfesionalRepository>(
          create: (_) => ProfesionalRepository(_api),
        ),
        Provider<PublicacioneRepository>(
          create: (_) => PublicacioneRepository(_api),
        ),
        Provider<FavoritoRepository>(create: (_) => FavoritoRepository(_api)),
        Provider<LikeRepository>(create: (_) => LikeRepository(_api)),
        Provider<PromocionRepository>(create: (_) => PromocionRepository(_api)),
        Provider<ResenaRepository>(create: (_) => ResenaRepository(_api)),
        Provider<DenunciaRepository>(create: (_) => DenunciaRepository(_api)),
        Provider<UsuarioRepository>(create: (_) => UsuarioRepository(_api)),
        Provider<VerificacionRepository>(
          create: (_) => VerificacionRepository(_api),
        ),
        Provider<FcmService>(create: (_) => FcmService(_api)),

        ChangeNotifierProvider<AuthViewModel>(
          create: (_) => AuthViewModel(AuthRepository(_api)),
        ),
        ChangeNotifierProvider<HomeViewModel>(
          create: (_) => HomeViewModel(CategoriaRepository(_api)),
        ),
        ChangeNotifierProvider<PublicacioneFeedViewModel>(
          create: (_) =>
              PublicacioneFeedViewModel(PublicacioneRepository(_api)),
        ),
        ChangeNotifierProvider<FavoritoViewModel>(
          create: (_) => FavoritoViewModel(FavoritoRepository(_api)),
        ),
        ChangeNotifierProvider<LikeViewModel>(
          create: (_) => LikeViewModel(LikeRepository(_api)),
        ),
        ChangeNotifierProvider<PromocionViewModel>(
          create: (ctx) => PromocionViewModel(ctx.read<PromocionRepository>()),
        ),
      ],
      child: MaterialApp(
        title: 'OficiosApp',
        theme: AppTheme.light,
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        home: const SplashScreen(),
      ),
    );
  }
}

// ── Splash ────────────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
    _init();
  }

  Future<void> _init() async {
    final authVm = context.read<AuthViewModel>();
    await Future.wait([
      authVm.checkSession(),
      Future.delayed(const Duration(milliseconds: 2200)),
    ]);

    // Precargar likes y registrar token FCM si ya hay sesión activa
    if (authVm.isLoggedIn && mounted) {
      context.read<LikeViewModel>().loadMisLikes();
      // FCM solo en móvil
      if (!kIsWeb && (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS)) {
        context.read<FcmService>().init();
      }
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen()),
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: const Color(0xFF685AFF),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.handyman_rounded,
                            color: Colors.white,
                            size: 40,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          'OficiosApp',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF001F3D),
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Conecta con los mejores profesionales',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF7B8A9A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 52),
              child: FadeTransition(
                opacity: _fade,
                child: Column(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: const Color(0xFF685AFF).withValues(alpha: 0.4),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Iniciando...',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        color: const Color(0xFF7B8A9A),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
