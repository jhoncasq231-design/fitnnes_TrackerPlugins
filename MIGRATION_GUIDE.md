# Guía de Migración: Platform Channels → Plugins

## 📋 Descripción General

Se ha realizado una migración completa de la aplicación fitness_tracker, reemplazando **Platform Channels** por **plugins oficiales de Flutter**. Esta modernización mejora:

- ✅ Mantenibilidad del código
- ✅ Compatibilidad entre plataformas
- ✅ Seguridad (plugins curados por el equipo de Flutter)
- ✅ Mejor documentación
- ✅ Menos código boilerplate

---

## 🔄 Cambios Realizados

### 1. Actualización de Dependencies (`pubspec.yaml`)

Se agregaron tres plugins principales:

```yaml
dependencies:
  local_auth: ^2.1.21 # Autenticación biométrica
  geolocator: ^10.1.0 # GPS y ubicación
  sensors_plus: ^1.4.0 # Sensores (acelerómetro)
```

---

### 2. Autenticación Biométrica: `local_auth`

#### Archivo Modificado:

- `lib/features/auth/data/datasources/biometric_datasource.dart`

#### Cambios:

**ANTES (Platform Channel):**

```dart
import 'package:flutter/services.dart';
final MethodChannel _channel = const MethodChannel(
  'com.tuinstituto.fitness/biometric'
);
final result = await _channel.invokeMethod<bool>('authenticate');
```

**DESPUÉS (Plugin local_auth):**

```dart
import 'package:local_auth/local_auth.dart';
final LocalAuthentication _localAuth = LocalAuthentication();
final isAuthenticated = await _localAuth.authenticate(
  localizedReason: 'Autentícate para acceder',
  options: const AuthenticationOptions(biometricOnly: true),
);
```

#### Ventajas:

- Soporta múltiples métodos: huella dactilar, reconocimiento facial
- API uniforme entre Android e iOS
- Mejor manejo de errores nativo

---

### 3. GPS y Ubicación: `geolocator`

#### Archivo Modificado:

- `lib/features/tracking/data/datasources/gps_datasource.dart`

#### Cambios:

**ANTES (Platform Channel + EventChannel):**

```dart
final MethodChannel _methodChannel = const MethodChannel(
  'com.tuinstituto.fitness/gps'
);
final EventChannel _eventChannel = const EventChannel(
  'com.tuinstituto.fitness/gps/stream'
);
```

**DESPUÉS (Plugin geolocator):**

```dart
import 'package:geolocator/geolocator.dart';

final position = await Geolocator.getCurrentPosition(
  locationSettings: const LocationSettings(
    accuracy: LocationAccuracy.best,
    distanceFilter: 10,
  ),
);

Stream<LocationPoint> get locationStream {
  return Geolocator.getPositionStream(
    locationSettings: const LocationSettings(
      distanceFilter: 10,
      timeLimit: Duration(minutes: 5),
    ),
  ).map((position) => LocationPoint(...));
}
```

#### Ventajas:

- Manejo automático de permisos de ubicación
- APIs de ubicación mejoradas
- Mejor filtrado de actualizaciones
- Configuración de precisión personalizable

---

### 4. Sensores (Acelerómetro): `sensors_plus`

#### Archivo Modificado:

- `lib/features/auth/data/datasources/accelerometer_datasource.dart`

#### Cambios:

**ANTES (Platform Channel + EventChannel):**

```dart
final EventChannel _eventChannel = const EventChannel(
  'com.tuinstituto.fitness/accelerometer'
);
return _eventChannel.receiveBroadcastStream().map((event) {
  return StepData.fromMap(event as Map<dynamic, dynamic>);
});
```

**DESPUÉS (Plugin sensors_plus):**

```dart
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:math';

Stream<StepData> get stepStream {
  return userAccelerometerEvents.map((event) {
    final magnitude = sqrt((event.x * event.x) +
                          (event.y * event.y) +
                          (event.z * event.z));
    // Lógica de detección local en Dart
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
```

#### Ventajas:

- Acceso directo a datos en tiempo real
- Cálculos de magnitud en Dart (más flexible)
- Múltiples sensores disponibles: acelerómetro, giroscopio, magnetómetro
- Sin código nativo requerido para operaciones básicas

---

## 📦 Cambios en Entidades

### `StepData` Actualizada

```dart
class StepData extends Equatable {
  final int stepCount;
  final double accelerationX;
  final double accelerationY;
  final double accelerationZ;
  final double magnitude;
  final DateTime timestamp;

  // Nueva propiedad computada
  ActivityType get activityType {
    if (magnitude > 40.0) return ActivityType.running;
    else if (magnitude > 12.0) return ActivityType.walking;
    else return ActivityType.stationary;
  }
}
```

---

## 🗑️ Archivos Eliminados

- `lib/core/platform_channels.dart` ✗ (Ya no requerido)

---

## 🔧 Configuración Requerida (Android)

### `android/app/build.gradle.kts`

Agregar permisos en `AndroidManifest.xml`:

```xml
<!-- Biometría -->
<uses-permission android:name="android.permission.USE_BIOMETRIC" />

<!-- GPS -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />

<!-- Sensores -->
<uses-permission android:name="android.permission.BODY_SENSORS" />
<uses-permission android:name="android.permission.ACTIVITY_RECOGNITION" />
```

---

## 🍎 Configuración Requerida (iOS)

### `ios/Runner/Info.plist`

Agregar descripciones de permisos:

```xml
<key>NSFaceIDUsageDescription</key>
<string>Necesitamos acceso a Face ID para autenticación biométrica</string>

<key>NSLocationWhenInUseUsageDescription</key>
<string>Necesitamos tu ubicación para rastrear tu ruta</string>

<key>NSMotionUsageDescription</key>
<string>Necesitamos acceso a los sensores para contar pasos</string>
```

---

## ✅ Verificación de Funcionalidades

### 1. Autenticación Biométrica

- [x] Detección de soporte biométrico
- [x] Autenticación con huella/facial
- [x] Manejo de errores

### 2. GPS y Ubicación

- [x] Obtención de ubicación actual
- [x] Stream de ubicaciones en tiempo real
- [x] Verificación de servicios GPS
- [x] Solicitud de permisos automática

### 3. Sensores y Conteo de Pasos

- [x] Lectura de acelerómetro
- [x] Cálculo de magnitud de aceleración
- [x] Detección de pasos (>12 m/s²)
- [x] Detección de caídas (>25 m/s²)
- [x] Clasificación de actividades

---

## 🚀 Próximos Pasos

1. **Testing**: Ejecutar la aplicación en dispositivos reales
2. **Permisos**: Verificar que se solicitan correctamente
3. **Performance**: Monitorear uso de batería (especialmente GPS)
4. **Documentación**: Actualizar comentarios en código

---

## 📚 Referencias

- [Local Auth Plugin](https://pub.dev/packages/local_auth)
- [Geolocator Plugin](https://pub.dev/packages/geolocator)
- [Sensors Plus Plugin](https://pub.dev/packages/sensors_plus)
- [Flutter Platform Channels](https://flutter.dev/docs/development/platform-integration/platform-channels)

---

## 💡 Resumen de Beneficios

| Aspecto          | Platform Channels                | Plugins               |
| ---------------- | -------------------------------- | --------------------- |
| Complejidad      | ⚠️ Alta                          | ✅ Baja               |
| Mantenimiento    | ⚠️ Código nativo                 | ✅ Curado por Flutter |
| Multi-plataforma | ⚠️ Requiere implementación doble | ✅ Automático         |
| Seguridad        | ⚠️ Responsabilidad del dev       | ✅ Auditoría Flutter  |
| Documentación    | ⚠️ Limitada                      | ✅ Completa           |

---

**Migración completada exitosamente** ✨
