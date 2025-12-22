import 'package:flutter/material.dart';
import 'dart:async';
import '../../../auth/data/datasources/accelerometer_datasource.dart';
import '../../../auth/domain/entities/fall_event.dart';
import '../../../steps/data/datasources/notification_datasource.dart';
import '../../data/datasources/gps_datasource.dart';

/// Widget para detección de caídas (RETO 2)
///
/// FUNCIONALIDADES:
/// - Monitoreo continuo del acelerómetro
/// - Detección automática de caídas (aceleración > 25 m/s²)
/// - Notificaciones push con ubicación GPS
/// - Historial de caídas detectadas
class FallDetectionWidget extends StatefulWidget {
  const FallDetectionWidget({super.key});

  @override
  State<FallDetectionWidget> createState() => _FallDetectionWidgetState();
}

class _FallDetectionWidgetState extends State<FallDetectionWidget> {
  // Datasources
  final AccelerometerDataSource _accelerometerDataSource = AccelerometerDataSourceImpl();
  final NotificationDatasource _notificationDatasource = NotificationDatasource();
  final GpsDataSource _gpsDataSource = GpsDataSourceImpl();

  // Estado
  bool _isMonitoring = false;
  List<FallEvent> _fallHistory = [];
  double? _currentLatitude;
  double? _currentLongitude;
  
  // Subscripciones
  StreamSubscription<FallEvent>? _fallSubscription;
  StreamSubscription? _locationSubscription;

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  @override
  void dispose() {
    _fallSubscription?.cancel();
    _locationSubscription?.cancel();
    super.dispose();
  }

  /// Inicializar servicios
  Future<void> _initializeServices() async {
    await _notificationDatasource.initialize();
    await _requestPermissions();
  }

  /// Solicitar permisos necesarios
  Future<void> _requestPermissions() async {
    // Permisos de sensores
    final sensorPermission = await _accelerometerDataSource.requestPermissions();
    if (!sensorPermission) {
      _showSnackBar('⚠️ Permisos de sensores requeridos');
    }

    // Permisos de GPS
    try {
      final gpsPermission = await _gpsDataSource.requestPermissions();
      if (!gpsPermission) {
        _showSnackBar('⚠️ Permisos de ubicación requeridos');
      }
    } catch (e) {
      print('Error solicitando permisos GPS: $e');
    }
  }

  /// Iniciar monitoreo
  void _startMonitoring() async {
    setState(() => _isMonitoring = true);

    // Iniciar acelerómetro
    await _accelerometerDataSource.startCounting();

    // Escuchar eventos de caída
    _fallSubscription = _accelerometerDataSource.fallStream.listen(
      (fallEvent) {
        _handleFallDetected(fallEvent);
      },
      onError: (error) {
        print('Error en stream de caídas: $error');
        _showSnackBar('Error al detectar caídas');
      },
    );

    // Escuchar ubicación GPS
    try {
      _locationSubscription = _gpsDataSource.locationStream.listen(
        (location) {
          setState(() {
            _currentLatitude = location.latitude;
            _currentLongitude = location.longitude;
          });
        },
        onError: (error) {
          print('Error en stream GPS: $error');
        },
      );
    } catch (e) {
      print('Error iniciando GPS: $e');
    }
  }

  /// Detener monitoreo
  void _stopMonitoring() async {
    await _accelerometerDataSource.stopCounting();
    _fallSubscription?.cancel();
    _locationSubscription?.cancel();
    
    setState(() => _isMonitoring = false);
  }

  /// Manejar caída detectada
  Future<void> _handleFallDetected(FallEvent fallEvent) async {
    // Agregar a historial
    setState(() {
      _fallHistory.insert(0, fallEvent);
      if (_fallHistory.length > 10) {
        _fallHistory.removeLast(); // Mantener solo las últimas 10
      }
    });

    // Obtener ubicación actual
    double lat = _currentLatitude ?? 0.0;
    double lng = _currentLongitude ?? 0.0;

    // Si no hay ubicación en stream, intentar obtenerla
    if (lat == 0.0 && lng == 0.0) {
      try {
        final location = await _gpsDataSource.getCurrentLocation();
        if (location != null) {
          lat = location.latitude;
          lng = location.longitude;
        }
      } catch (e) {
        print('Error obteniendo ubicación: $e');
      }
    }

    // Mostrar notificación
    await _notificationDatasource.showFallDetectionNotification(
      latitude: lat,
      longitude: lng,
    );

    // Mostrar alerta en la app
    if (mounted) {
      _showFallAlert(fallEvent, lat, lng);
    }
  }

  /// Mostrar alerta de caída
  void _showFallAlert(FallEvent fallEvent, double lat, double lng) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.warning_rounded,
              color: fallEvent.isSevere ? Colors.red : Colors.orange,
              size: 32,
            ),
            const SizedBox(width: 12),
            const Text('¡Caída Detectada!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAlertRow(
              Icons.speed,
              'Aceleración',
              '${fallEvent.magnitude.toStringAsFixed(2)} m/s²',
            ),
            const SizedBox(height: 8),
            _buildAlertRow(
              Icons.access_time,
              'Hora',
              fallEvent.formattedTime,
            ),
            const SizedBox(height: 8),
            _buildAlertRow(
              Icons.warning,
              'Severidad',
              fallEvent.severityLevel,
            ),
            const Divider(height: 24),
            if (lat != 0.0 && lng != 0.0) ...[
              const Text(
                'Ubicación:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('Lat: ${lat.toStringAsFixed(6)}'),
              Text('Lng: ${lng.toStringAsFixed(6)}'),
            ] else
              const Text(
                '📍 Ubicación no disponible',
                style: TextStyle(color: Colors.grey),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Estoy bien'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showSnackBar('En una app real, se llamaría a emergencias');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('🚨 Emergencia'),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey[700]),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w500)),
        Text(value, style: const TextStyle(color: Colors.black87)),
      ],
    );
  }

  /// Limpiar historial
  void _clearHistory() {
    setState(() => _fallHistory.clear());
    _showSnackBar('Historial limpiado');
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ═══════════════════════════════════════════════════════════
            // ENCABEZADO
            // ═══════════════════════════════════════════════════════════
            Row(
              children: [
                Icon(
                  Icons.health_and_safety,
                  size: 32,
                  color: _isMonitoring ? Colors.green : Colors.grey,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Detección de Caídas',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ═══════════════════════════════════════════════════════════
            // ESTADO DEL MONITOREO
            // ═══════════════════════════════════════════════════════════
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _isMonitoring ? Colors.green[50] : Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _isMonitoring ? Colors.green : Colors.grey,
                  width: 2,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isMonitoring ? Icons.check_circle : Icons.cancel,
                    color: _isMonitoring ? Colors.green : Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _isMonitoring ? '✅ Monitoreo activo' : '⭕ Monitoreo inactivo',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isMonitoring ? Colors.green : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // ═══════════════════════════════════════════════════════════
            // UBICACIÓN ACTUAL
            // ═══════════════════════════════════════════════════════════
            if (_isMonitoring && _currentLatitude != null && _currentLongitude != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.location_on, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Ubicación GPS:',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Lat: ${_currentLatitude!.toStringAsFixed(6)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Text(
                      'Lng: ${_currentLongitude!.toStringAsFixed(6)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // ═══════════════════════════════════════════════════════════
            // BOTONES DE CONTROL
            // ═══════════════════════════════════════════════════════════
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isMonitoring ? _stopMonitoring : _startMonitoring,
                    icon: Icon(_isMonitoring ? Icons.stop : Icons.play_arrow),
                    label: Text(_isMonitoring ? 'Detener' : 'Iniciar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isMonitoring ? Colors.red : Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                if (_fallHistory.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    onPressed: _clearHistory,
                    icon: const Icon(Icons.delete_outline),
                    tooltip: 'Limpiar historial',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey[200],
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),

            // ═══════════════════════════════════════════════════════════
            // HISTORIAL DE CAÍDAS
            // ═══════════════════════════════════════════════════════════
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Historial de Caídas',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _fallHistory.isEmpty ? Colors.grey[200] : Colors.red[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_fallHistory.length}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _fallHistory.isEmpty ? Colors.grey : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Lista de caídas
            if (_fallHistory.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'No se han detectado caídas',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              SizedBox(
                height: 200,
                child: ListView.builder(
                  itemCount: _fallHistory.length,
                  itemBuilder: (context, index) {
                    final fall = _fallHistory[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          Icons.warning_rounded,
                          color: fall.isSevere ? Colors.red : Colors.orange,
                        ),
                        title: Text(
                          '${fall.magnitude.toStringAsFixed(2)} m/s²',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          '${fall.formattedTime} • ${fall.severityLevel}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () {
                          _showSnackBar('Caída #${index + 1} detectada');
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}