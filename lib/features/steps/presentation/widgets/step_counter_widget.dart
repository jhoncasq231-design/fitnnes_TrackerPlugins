import 'package:flutter/material.dart';
import 'dart:async';
import '../../../auth/data/datasources/accelerometer_datasource.dart';
import '../../../auth/domain/entities/step_data.dart';
import '../../data/datasources/notification_datasource.dart';

/// Widget que muestra el contador de pasos con notificaciones
///
/// MEJORAS:
/// - ✅ Notificaciones al alcanzar 30 pasos (RETO 1)
/// - ✅ Visualización de progreso circular
/// - ✅ Cálculo de calorías
/// - ✅ Detección de actividad mejorada
class StepCounterWidget extends StatefulWidget {
  const StepCounterWidget({super.key});

  @override
  State<StepCounterWidget> createState() => _StepCounterWidgetState();
}

class _StepCounterWidgetState extends State<StepCounterWidget> {
  // Datasources
  final AccelerometerDataSource _dataSource = AccelerometerDataSourceImpl();
  final NotificationDatasource _notificationDatasource = NotificationDatasource();

  // Estado
  StreamSubscription<StepData>? _subscription;
  StepData? _currentData;
  bool _isTracking = false;
  bool _goalReached = false; // Evitar notificaciones repetidas

  // Meta de pasos (RETO 1)
  static const int STEP_GOAL = 30;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  /// Inicializar sistema de notificaciones
  Future<void> _initializeNotifications() async {
    await _notificationDatasource.initialize();
  }

  void _toggleTracking() {
    if (_isTracking) {
      _stopTracking();
    } else {
      _startTracking();
    }
  }

  void _startTracking() async {
    // Solicitar permisos
    final hasPermission = await _dataSource.requestPermissions();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permisos de sensores denegados'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    // Reiniciar meta
    setState(() {
      _goalReached = false;
    });

    await _dataSource.startCounting();

    // SUSCRIBIRSE AL STREAM
    _subscription = _dataSource.stepStream.listen(
      (data) {
        setState(() {
          _currentData = data;
        });

        // ═══════════════════════════════════════════════════════════
        // RETO 1: VERIFICAR META DE PASOS
        // ═══════════════════════════════════════════════════════════
        if (data.stepCount >= STEP_GOAL && !_goalReached) {
          _goalReached = true;
          _notificationDatasource.showStepGoalNotification(data.stepCount);
          _showGoalAchievedDialog();
        }
      },
      onError: (error) {
        print('Error en stream: $error');
      },
    );

    setState(() {
      _isTracking = true;
    });
  }

  void _stopTracking() async {
    await _dataSource.stopCounting();
    _subscription?.cancel();

    setState(() {
      _isTracking = false;
    });
  }

  /// Mostrar diálogo cuando se alcanza la meta
  void _showGoalAchievedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.celebration, color: Colors.amber, size: 32),
            SizedBox(width: 12),
            Text('¡Meta Alcanzada!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              '🎉 ¡Felicidades!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Has completado ${_currentData?.stepCount ?? 0} pasos',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),
            Text(
              'Calorías quemadas: ${_currentData?.estimatedCalories.toStringAsFixed(1) ?? 0}',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Calcular progreso hacia la meta
    double progress = _currentData != null 
        ? (_currentData!.stepCount / STEP_GOAL).clamp(0.0, 1.0)
        : 0.0;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ═══════════════════════════════════════════════════════════
            // HEADER CON BOTÓN
            // ═══════════════════════════════════════════════════════════
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Contador de Pasos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: _toggleTracking,
                  icon: Icon(_isTracking ? Icons.stop : Icons.play_arrow),
                  label: Text(_isTracking ? 'Detener' : 'Iniciar'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _isTracking ? Colors.red : Colors.green,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 12),

            // ═══════════════════════════════════════════════════════════
            // INDICADOR CIRCULAR DE PROGRESO
            // ═══════════════════════════════════════════════════════════
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 180,
                  height: 180,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 14,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      _goalReached ? Colors.green : const Color(0xFF6366F1),
                    ),
                  ),
                ),
                Column(
                  children: [
                    // Contador principal
                    Text(
                      '${_currentData?.stepCount ?? 0}',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF6366F1),
                      ),
                    ),
                    // Meta
                    Text(
                      'de $STEP_GOAL pasos',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    // Progreso en porcentaje
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // ═══════════════════════════════════════════════════════════
            // MENSAJE DE META ALCANZADA
            // ═══════════════════════════════════════════════════════════
            if (_goalReached)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.celebration, color: Colors.green),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '¡Meta alcanzada! 🎉',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ═══════════════════════════════════════════════════════════
            // INDICADORES DE ACTIVIDAD Y CALORÍAS
            // ═══════════════════════════════════════════════════════════
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Actividad actual
                _buildInfoChip(
                  icon: _getActivityIcon(_currentData?.activityType),
                  label: _getActivityLabel(_currentData?.activityType),
                  color: _getActivityColor(_currentData?.activityType),
                ),
                // Calorías estimadas
                _buildInfoChip(
                  icon: Icons.local_fire_department,
                  label: '${_currentData?.estimatedCalories.toStringAsFixed(1) ?? "0"} cal',
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ═══════════════════════════════════════════════════════════
            // INFORMACIÓN ADICIONAL
            // ═══════════════════════════════════════════════════════════
            if (_isTracking && _currentData != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat(
                      'Distancia',
                      '${(_currentData!.stepCount * 0.0008).toStringAsFixed(2)} km',
                      Icons.straighten,
                    ),
                    _buildStat(
                      'Ritmo',
                      _currentData!.activityType == ActivityType.running 
                          ? 'Alto' 
                          : _currentData!.activityType == ActivityType.walking 
                              ? 'Medio' 
                              : 'Bajo',
                      Icons.speed,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ═══════════════════════════════════════════════════════════
  // WIDGETS AUXILIARES
  // ═══════════════════════════════════════════════════════════

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════
  // HELPERS PARA ACTIVIDADES
  // ═══════════════════════════════════════════════════════════

  IconData _getActivityIcon(ActivityType? type) {
    switch (type) {
      case ActivityType.walking:
        return Icons.directions_walk;
      case ActivityType.running:
        return Icons.directions_run;
      case ActivityType.stationary:
        return Icons.accessibility_new;
      default:
        return Icons.help_outline;
    }
  }

  String _getActivityLabel(ActivityType? type) {
    switch (type) {
      case ActivityType.walking:
        return 'Caminando';
      case ActivityType.running:
        return 'Corriendo';
      case ActivityType.stationary:
        return 'Quieto';
      default:
        return 'Detectando...';
    }
  }

  Color _getActivityColor(ActivityType? type) {
    switch (type) {
      case ActivityType.walking:
        return Colors.blue;
      case ActivityType.running:
        return Colors.red;
      case ActivityType.stationary:
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}