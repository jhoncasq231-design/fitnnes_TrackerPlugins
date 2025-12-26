//lib\features\tracking\data\datasources\gps_datasource.dart

import 'package:geolocator/geolocator.dart';
import '../../domain/entities/location_point.dart';

/// DataSource para GPS usando el plugin geolocator
///
/// VENTAJAS DEL PLUGIN:
/// - Manejo automático de permisos
/// - APIs consistentes entre Android e iOS
/// - Mejor manejo de errores
/// - Menos código boilerplate
abstract class GpsDataSource {
  Future<LocationPoint?> getCurrentLocation();
  Stream<LocationPoint> get locationStream;
  Future<bool> isGpsEnabled();
  Future<bool> requestPermissions();
}

class GpsDataSourceImpl implements GpsDataSource {
  /// Stream para monitorear cambios de ubicación
  Stream<LocationPoint>? _locationStreamCache;

  @override
  Future<LocationPoint?> getCurrentLocation() async {
    try {
      // Verificar servicios de ubicación
      final isLocationServiceEnabled =
          await Geolocator.isLocationServiceEnabled();

      if (!isLocationServiceEnabled) {
        print('Servicios de ubicación deshabilitados');
        return null;
      }

      // Obtener posición actual
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.best,
      );

      return LocationPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          position.timestamp!.millisecondsSinceEpoch,
        ),
      );
    } catch (e) {
      print('Error obteniendo ubicación: $e');
      return null;
    }
  }

  @override
  Stream<LocationPoint> get locationStream {
    // Usar caché para evitar crear múltiples streams
    _locationStreamCache ??= Geolocator.getPositionStream().map((position) {
      return LocationPoint(
        latitude: position.latitude,
        longitude: position.longitude,
        accuracy: position.accuracy,
        altitude: position.altitude,
        timestamp: DateTime.fromMillisecondsSinceEpoch(
          position.timestamp!.millisecondsSinceEpoch,
        ),
      );
    });

    return _locationStreamCache!;
  }

  @override
  Future<bool> isGpsEnabled() async {
    try {
      return await Geolocator.isLocationServiceEnabled();
    } catch (e) {
      print('Error verificando GPS: $e');
      return false;
    }
  }

  @override
  Future<bool> requestPermissions() async {
    try {
      // Verificar permisos actuales
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        // Solicitar permisos
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        // Permisos denegados permanentemente
        // Abrir configuración de la aplicación
        await Geolocator.openLocationSettings();
        return false;
      }

      return permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always;
    } catch (e) {
      print('Error solicitando permisos GPS: $e');
      return false;
    }
  }
}
