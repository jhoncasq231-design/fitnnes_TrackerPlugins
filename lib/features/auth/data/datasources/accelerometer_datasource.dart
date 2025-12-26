import 'package:permission_handler/permission_handler.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:math';
import '../../domain/entities/step_data.dart';
import '../../domain/entities/fall_event.dart';

/// DataSource para acelerómetro usando el plugin sensors_plus
///
/// MEJORAS CON SENSORS_PLUS:
/// - ✅ Acceso directo a streams de sensores
/// - ✅ Cálculo de magnitud de aceleración
/// - ✅ Detección de pasos mediante algoritmos de detección
/// - ✅ Detección de caídas (aceleración > 25 m/s²)
abstract class AccelerometerDataSource {
  /// Stream de datos de pasos
  Stream<StepData> get stepStream;

  /// Stream de eventos de caída
  Stream<FallEvent> get fallStream;

  Future<void> startCounting();
  Future<void> stopCounting();
  Future<void> resetSteps();
  Future<bool> requestPermissions();
}

class AccelerometerDataSourceImpl implements AccelerometerDataSource {
  // ═══════════════════════════════════════════════════════════
  // CONSTANTES PARA DETECCIÓN
  // ═══════════════════════════════════════════════════════════
  static const double FALL_THRESHOLD = 25.0; // m/s² para detectar caídas
  static const double STEP_THRESHOLD = 12.0; // m/s² para detectar pasos
  static const int PEAK_WINDOW = 30; // Ventana de análisis de picos

  // ═══════════════════════════════════════════════════════════
  // ESTADO INTERNO
  // ═══════════════════════════════════════════════════════════
  int _stepCount = 0;
  bool _isMonitoring = false;
  DateTime _lastStepTime = DateTime.now();
  final List<double> _accelerationBuffer = [];

  @override
  Future<bool> requestPermissions() async {
    try {
      // Solicitar permisos necesarios para sensores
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

  @override
  Future<void> startCounting() async {
    _isMonitoring = true;
    _stepCount = 0;
  }

  @override
  Future<void> stopCounting() async {
    _isMonitoring = false;
  }

  @override
  Future<void> resetSteps() async {
    _stepCount = 0;
    _accelerationBuffer.clear();
    _lastStepTime = DateTime.now();
  }

  // ═══════════════════════════════════════════════════════════
  // STREAM DE PASOS
  // ═══════════════════════════════════════════════════════════
  @override
  Stream<StepData> get stepStream {
    /// Acceder al stream del acelerómetro del plugin sensors_plus
    /// userAccelerometerEvents proporciona datos sin gravedad
    return userAccelerometerEvents.map((event) {
      // Calcular magnitud de la aceleración
      final magnitude = _calculateMagnitude(event.x, event.y, event.z);

      // Agregar a buffer para análisis
      _accelerationBuffer.add(magnitude);
      if (_accelerationBuffer.length > PEAK_WINDOW) {
        _accelerationBuffer.removeAt(0);
      }

      // Detectar pasos si estamos monitoreando
      if (_isMonitoring && magnitude > STEP_THRESHOLD) {
        final now = DateTime.now();

        // Evitar contar múltiples pasos en muy corto tiempo (< 300ms)
        if (now.difference(_lastStepTime).inMilliseconds > 300) {
          _stepCount++;
          _lastStepTime = now;
        }
      }

      return StepData(
        stepCount: _stepCount,
        accelerationX: event.x,
        accelerationY: event.y,
        accelerationZ: event.z,
        magnitude: magnitude,
        timestamp: DateTime.now(),
      );
    });
  }

  // ═══════════════════════════════════════════════════════════
  // STREAM DE CAÍDAS
  // ═══════════════════════════════════════════════════════════
  @override
  Stream<FallEvent> get fallStream {
    /// Usar el stream del acelerómetro para detectar caídas
    return userAccelerometerEvents
        .map((event) {
          final magnitude = _calculateMagnitude(event.x, event.y, event.z);

          // Solo emitir si detectamos una aceleración anómala (posible caída)
          if (magnitude > FALL_THRESHOLD) {
            return FallEvent(
              timestamp: DateTime.now(),
              magnitude: magnitude,
              stepCount: _stepCount,
              activityType: _classifyActivity(magnitude),
            );
          }
          return null;
        })
        .where((event) => event != null) // Filtrar nulos
        .cast<FallEvent>(); // Convertir a Stream<FallEvent>
  }

  // ═══════════════════════════════════════════════════════════
  // FUNCIONES AUXILIARES
  // ═══════════════════════════════════════════════════════════

  /// Calcular la magnitud del vector de aceleración
  /// Fórmula: √(x² + y² + z²)
  double _calculateMagnitude(double x, double y, double z) {
    return sqrt((x * x) + (y * y) + (z * z));
  }

  /// Clasificar el tipo de actividad según la magnitud de aceleración
  String _classifyActivity(double magnitude) {
    if (magnitude > 40.0) {
      return 'fall'; // Posible caída libre
    } else if (magnitude > 25.0) {
      return 'high_impact'; // Impacto alto
    } else if (magnitude > 12.0) {
      return 'walking'; // Caminata
    } else {
      return 'idle'; // Inactivo
    }
  }
}
