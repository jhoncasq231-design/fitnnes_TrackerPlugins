import 'package:flutter/material.dart'; // IMPORTANTE: Para usar Colors.red
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Datasource para manejar notificaciones locales
class NotificationDatasource {
  // Instancia del plugin de notificaciones
  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  /// Inicializar notificaciones
  Future<void> initialize() async {
    // Configuración para Android
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    
    // Configuración para iOS
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    // Configuración general
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    // Inicializar plugin
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Aquí puedes manejar cuando el usuario toque la notificación
        debugPrint('Notificación tocada: ${details.payload}');
      },
    );

    // Solicitar permisos en Android 13+
    await _requestPermissions();
  }

  /// Solicitar permisos de notificación
  Future<void> _requestPermissions() async {
    final androidPlugin = _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    
    await androidPlugin?.requestNotificationsPermission();
  }

  /// Mostrar notificación de meta alcanzada
  Future<void> showStepGoalNotification(int steps) async {
    const androidDetails = AndroidNotificationDetails(
      'step_goal_channel', // ID del canal
      'Metas de Pasos',    // Nombre del canal
      channelDescription: 'Notificaciones cuando alcanzas tu meta de pasos',
      importance: Importance.high,
      priority: Priority.high,
      ticker: 'Meta alcanzada',
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Mostrar notificación
    await _notifications.show(
      0, // ID de la notificación
      '🎉 ¡Meta Alcanzada!',
      'Has completado $steps pasos. ¡Sigue así!',
      notificationDetails,
      payload: 'step_goal_$steps',
    );
  }

  /// Mostrar notificación de caída detectada
  Future<void> showFallDetectionNotification({
    required double latitude,
    required double longitude,
  }) async {
    // Se usa 'final' porque Colors.red no es una constante pura de tiempo de compilación
    final androidDetails = AndroidNotificationDetails(
      'fall_detection_channel',
      'Detección de Caídas',
      channelDescription: 'Alertas cuando se detecta una posible caída',
      importance: Importance.max,
      priority: Priority.max,
      ticker: 'Caída detectada',
      icon: '@mipmap/ic_launcher',
      enableVibration: true,
      playSound: true,
      color: Colors.red, // Color de alerta
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      interruptionLevel: InterruptionLevel.critical,
    );

    // Al contener un objeto 'final' (androidDetails), notificationDetails también debe ser 'final'
    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      1,
      '⚠️ Caída Detectada',
      'Ubicación: $latitude, $longitude\n¿Estás bien?',
      notificationDetails,
      payload: 'fall_$latitude,$longitude',
    );
  }

  /// Cancelar todas las notificaciones
  Future<void> cancelAll() async {
    await _notifications.cancelAll();
  }
}