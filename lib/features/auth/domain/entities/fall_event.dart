/// Entidad que representa un evento de caída detectado
///
/// RETO 2: Detección de Caídas
/// - Se crea cuando la aceleración supera 25 m/s²
/// - Contiene información del momento exacto de la caída
class FallEvent {
  /// Momento exacto en que se detectó la caída
  final DateTime timestamp;
  
  /// Magnitud de la aceleración (m/s²)
  final double magnitude;
  
  /// Número de pasos al momento de la caída
  final int stepCount;
  
  /// Tipo de actividad al momento de la caída
  final String activityType;

  FallEvent({
    required this.timestamp,
    required this.magnitude,
    required this.stepCount,
    required this.activityType,
  });

  /// Crear desde un mapa (útil para deserialización)
  factory FallEvent.fromMap(Map<dynamic, dynamic> map) {
    return FallEvent(
      timestamp: DateTime.now(),
      magnitude: map['magnitude'] as double? ?? 0.0,
      stepCount: map['stepCount'] as int? ?? 0,
      activityType: map['activityType'] as String? ?? 'unknown',
    );
  }

  /// Convertir a mapa (útil para serialización)
  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'magnitude': magnitude,
      'stepCount': stepCount,
      'activityType': activityType,
    };
  }

  /// Descripción legible para humanos
  @override
  String toString() {
    return 'FallEvent('
        'timestamp: ${_formatTime(timestamp)}, '
        'magnitude: ${magnitude.toStringAsFixed(2)} m/s², '
        'steps: $stepCount, '
        'activity: $activityType'
        ')';
  }

  /// Formatear hora para mostrar
  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
           '${time.minute.toString().padLeft(2, '0')}:'
           '${time.second.toString().padLeft(2, '0')}';
  }

  /// Obtener descripción de severidad basada en la magnitud
  String get severityLevel {
    if (magnitude > 40) return 'Crítica';
    if (magnitude > 30) return 'Alta';
    if (magnitude > 25) return 'Moderada';
    return 'Baja';
  }

  /// Obtener color asociado a la severidad
  String get severityColor {
    if (magnitude > 40) return '#FF0000'; // Rojo
    if (magnitude > 30) return '#FF6B00'; // Naranja oscuro
    if (magnitude > 25) return '#FFA500'; // Naranja
    return '#FFFF00'; // Amarillo
  }

  /// Verificar si es una caída grave
  bool get isSevere => magnitude > 30;

  /// Obtener hora formateada para mostrar
  String get formattedTime => _formatTime(timestamp);

  /// Obtener fecha formateada
  String get formattedDate {
    return '${timestamp.day.toString().padLeft(2, '0')}/'
           '${timestamp.month.toString().padLeft(2, '0')}/'
           '${timestamp.year}';
  }

  /// Comparar eventos (útil para ordenar listas)
  int compareTo(FallEvent other) {
    return other.timestamp.compareTo(timestamp); // Más reciente primero
  }

  /// Copiar con modificaciones
  FallEvent copyWith({
    DateTime? timestamp,
    double? magnitude,
    int? stepCount,
    String? activityType,
  }) {
    return FallEvent(
      timestamp: timestamp ?? this.timestamp,
      magnitude: magnitude ?? this.magnitude,
      stepCount: stepCount ?? this.stepCount,
      activityType: activityType ?? this.activityType,
    );
  }
}