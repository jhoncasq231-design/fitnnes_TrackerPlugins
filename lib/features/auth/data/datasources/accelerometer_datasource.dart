import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:fitness_tracker/core/platform_channels.dart';
import '../../domain/entities/step_data.dart';
import '../../domain/entities/fall_event.dart';

/// DataSource para acelerómetro usando EventChannel
///
/// MEJORAS:
/// - ✅ Stream de pasos (existente)
/// - ✅ Stream de caídas (RETO 2)
/// - ✅ Detección de aceleración > 25 m/s²
/// - ✅ Arquitectura limpia con abstract class
abstract class AccelerometerDataSource {
  /// Stream de datos de pasos
  Stream<StepData> get stepStream;
  
  /// Stream de eventos de caída (RETO 2)
  Stream<FallEvent> get fallStream;
  
  Future<void> startCounting();
  Future<void> stopCounting();
  Future<void> resetSteps();
  Future<bool> requestPermissions();
}

class AccelerometerDataSourceImpl implements AccelerometerDataSource {
  /// EventChannel: para recibir stream de datos del sensor
  final EventChannel _eventChannel = const EventChannel(
    PlatformChannels.accelerometer
  );

  /// MethodChannel auxiliar: para control (start/stop/reset)
  final MethodChannel _methodChannel = const MethodChannel(
    '${PlatformChannels.accelerometer}/control'
  );

  // ═══════════════════════════════════════════════════════════
  // CONSTANTE PARA DETECCIÓN DE CAÍDAS (RETO 2)
  // ═══════════════════════════════════════════════════════════
  static const double FALL_THRESHOLD = 25.0; // m/s²

  // ═══════════════════════════════════════════════════════════
  // STREAM DE PASOS
  // ═══════════════════════════════════════════════════════════
  @override
  Stream<StepData> get stepStream {
    /// receiveBroadcastStream(): crea un stream que recibe
    /// datos continuamente desde el lado Android
    return _eventChannel.receiveBroadcastStream().map((event) {
      return StepData.fromMap(event as Map<dynamic, dynamic>);
    });
  }

  // ═══════════════════════════════════════════════════════════
  // STREAM DE CAÍDAS (RETO 2)
  // ═══════════════════════════════════════════════════════════
  @override
  Stream<FallEvent> get fallStream {
    /// Filtrar eventos donde la magnitud supera el umbral
    /// y convertirlos a FallEvent
    return _eventChannel.receiveBroadcastStream()
        .map((event) {
          final map = event as Map<dynamic, dynamic>;
          final magnitude = map['magnitude'] as double? ?? 0.0;
          
          // Solo emitir si detectamos una caída
          if (magnitude > FALL_THRESHOLD) {
            return FallEvent(
              timestamp: DateTime.now(),
              magnitude: magnitude,
              stepCount: map['stepCount'] as int? ?? 0,
              activityType: map['activityType'] as String? ?? 'unknown',
            );
          }
          return null;
        })
        .where((event) => event != null) // Filtrar nulos
        .cast<FallEvent>(); // Convertir a Stream<FallEvent>
  }

  // ═══════════════════════════════════════════════════════════
  // MÉTODOS DE CONTROL
  // ═══════════════════════════════════════════════════════════

  @override
  Future<void> startCounting() async {
    try {
      await _methodChannel.invokeMethod('start');
    } on PlatformException catch (e) {
      throw Exception('Error al iniciar contador: ${e.message}');
    }
  }

  @override
  Future<void> stopCounting() async {
    try {
      await _methodChannel.invokeMethod('stop');
    } on PlatformException catch (e) {
      throw Exception('Error al detener contador: ${e.message}');
    }
  }

  @override
  Future<void> resetSteps() async {
    try {
      await _methodChannel.invokeMethod('reset');
    } on PlatformException catch (e) {
      throw Exception('Error al reiniciar contador: ${e.message}');
    }
  }

  // ═══════════════════════════════════════════════════════════
  // SOLICITUD DE PERMISOS
  // ═══════════════════════════════════════════════════════════

  @override
  Future<bool> requestPermissions() async {
    try {
      // Solicitar permisos necesarios
      final activityStatus = await Permission.activityRecognition.request();
      final sensorsStatus = await Permission.sensors.request();
      
      // Ambos permisos deben estar concedidos
      return activityStatus.isGranted && sensorsStatus.isGranted;
    } catch (e) {
      print('Error solicitando permisos: $e');
      return false;
    }
  }

  /// Verificar si los permisos están concedidos
  Future<bool> hasPermissions() async {
    final activityStatus = await Permission.activityRecognition.status;
    final sensorsStatus = await Permission.sensors.status;
    return activityStatus.isGranted && sensorsStatus.isGranted;
  }
}