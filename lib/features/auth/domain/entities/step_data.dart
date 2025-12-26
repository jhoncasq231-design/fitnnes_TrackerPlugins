//lib\features\auth\domain\entities\step_data.dart
import 'package:equatable/equatable.dart';

/// Tipos de actividad detectados
enum ActivityType {
  stationary, // Quieto
  walking, // Caminando
  running, // Corriendo
}

/// Datos del acelerómetro
class StepData extends Equatable {
  final int stepCount;
  final double accelerationX;
  final double accelerationY;
  final double accelerationZ;
  final double magnitude;
  final DateTime timestamp;

  const StepData({
    required this.stepCount,
    required this.accelerationX,
    required this.accelerationY,
    required this.accelerationZ,
    required this.magnitude,
    required this.timestamp,
  });

  /// Calorías estimadas (0.04 cal por paso)
  double get estimatedCalories => stepCount * 0.04;

  /// Detectar tipo de actividad basado en la magnitud
  ActivityType get activityType {
    if (magnitude > 40.0) {
      return ActivityType.running;
    } else if (magnitude > 12.0) {
      return ActivityType.walking;
    } else {
      return ActivityType.stationary;
    }
  }

  @override
  List<Object> get props => [stepCount, magnitude, timestamp];
}
