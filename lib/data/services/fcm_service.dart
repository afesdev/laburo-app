import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Handler de mensajes en BACKGROUND / APP CERRADA
// DEBE ser una función top-level (fuera de cualquier clase)
// ─────────────────────────────────────────────────────────────────────────────
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // No necesitamos inicializar Firebase aquí porque flutter ya lo hace,
  // pero sí mostramos la notificación local si tiene datos
  debugPrint('[FCM Background] Mensaje recibido: ${message.messageId}');
  await FcmService.mostrarNotificacionLocal(message);
}

// ─────────────────────────────────────────────────────────────────────────────
// Plugin de notificaciones locales (singleton)
// ─────────────────────────────────────────────────────────────────────────────
final FlutterLocalNotificationsPlugin _localNotifications =
    FlutterLocalNotificationsPlugin();

const _androidChannel = AndroidNotificationChannel(
  'oficiosapp_default',        // id — debe coincidir con AndroidManifest
  'OficiosApp Notificaciones', // nombre visible en ajustes del sistema
  description: 'Notificaciones de promociones y actividad en OficiosApp',
  importance: Importance.high,
  playSound: true,
);

// ─────────────────────────────────────────────────────────────────────────────
// Servicio principal FCM
// ─────────────────────────────────────────────────────────────────────────────
class FcmService {
  final ApiService _api;
  FcmService(this._api);

  // Lazy: se accede solo dentro de init(), que ya está guardado por plataforma
  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  // Callback de navegación — lo asigna main.dart después de crear el Navigator
  static void Function(String tipo, String? id)? onNotificationTap;

  // ── Inicialización completa (llámala una vez al iniciar la app) ───────────
  static Future<void> initLocal() async {
    // Crear el canal de Android (necesario para Android 8+)
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);

    // Inicializar plugin
    const initSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: false, // lo pedimos via FCM
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Usuario tocó la notificación local (app en foreground o background)
        _handleTap(details.payload);
      },
    );
  }

  // ── Mostrar notificación local (usado en foreground y background) ─────────
  static Future<void> mostrarNotificacionLocal(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final tipo = message.data['tipo'] ?? '';
    final id   = message.data['promocion_id']
               ?? message.data['profesional_id']
               ?? message.data['estado'];
    final payload = '$tipo|$id';

    await _localNotifications.show(
      message.hashCode,
      notification.title ?? 'OficiosApp',
      notification.body  ?? '',
      NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: payload,
    );
  }

  // ── Inicializar FCM para el usuario logueado ───────────────────────────────
  Future<void> init() async {
    try {
      // 1 — Pedir permisos
      final settings = await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('[FCM] Permisos denegados por el usuario');
        return;
      }

      // 2 — Registrar handler de mensajes en background/app cerrada
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

      // 3 — Handler de mensajes en FOREGROUND (app abierta)
      FirebaseMessaging.onMessage.listen((message) async {
        debugPrint('[FCM Foreground] ${message.notification?.title}');
        await mostrarNotificacionLocal(message);
      });

      // 4 — Handler cuando el usuario toca la notificación (app en background, no cerrada)
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        final tipo = message.data['tipo'] ?? '';
        final id   = message.data['promocion_id'];
        _handleTap('$tipo|$id');
      });

      // 5 — Verificar si la app fue abierta desde una notificación (app cerrada)
      final initial = await _messaging.getInitialMessage();
      if (initial != null) {
        final tipo = initial.data['tipo'] ?? '';
        final id   = initial.data['promocion_id'];
        // Pequeño delay para que el Navigator esté listo
        await Future.delayed(const Duration(milliseconds: 500));
        _handleTap('$tipo|$id');
      }

      // 6 — Obtener y registrar token en el backend
      final token = await _messaging.getToken();
      if (token != null) {
        await _registrarToken(token);

        // Actualizar si el token cambia
        _messaging.onTokenRefresh.listen((newToken) async {
          await _registrarToken(newToken);
        });
      }
    } catch (e) {
      debugPrint('[FCM] Error durante inicialización: $e');
    }
  }

  // ── Registrar token en el backend ─────────────────────────────────────────
  Future<void> _registrarToken(String token) async {
    try {
      final plataforma = _getPlataforma();
      await _api.post('/auth/fcm-token', body: {
        'token': token,
        'plataforma': plataforma,
      });
      debugPrint('[FCM] Token registrado ($plataforma): ${token.substring(0, 20)}…');
    } catch (e) {
      debugPrint('[FCM] Error registrando token: $e');
    }
  }

  // ── Navegar según el tipo de notificación ─────────────────────────────────
  static void _handleTap(String? payload) {
    if (payload == null || payload.isEmpty) return;
    final parts = payload.split('|');
    final tipo  = parts.isNotEmpty ? parts[0] : '';
    final id    = parts.length > 1 && parts[1] != 'null' ? parts[1] : null;
    debugPrint('[FCM] Tap en notificación tipo=$tipo id=$id');
    onNotificationTap?.call(tipo, id);
  }

  String _getPlataforma() {
    if (kIsWeb) return 'web';
    if (Platform.isIOS) return 'ios';
    return 'android';
  }
}
