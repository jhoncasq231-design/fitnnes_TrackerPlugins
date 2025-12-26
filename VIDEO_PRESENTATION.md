# 🎬 VIDEO: Integración de Plugins en Fitness Tracker

## 📋 Información del Video

**Estudiante:** [Tu Nombre]  
**Fecha:** 25 de Diciembre, 2025  
**Duración:** 3 minutos máximo  
**Tema:** Migración de Platform Channels a Plugins Oficiales de Flutter

---

## 🎥 Link del Video

### **[INSERTA TU LINK AQUÍ]**

Opciones recomendadas:
- ▶️ YouTube (privado o público)
- ▶️ Google Drive
- ▶️ OneDrive
- ▶️ Loom
- ▶️ Drive de Microsoft Teams

---

## 📁 Archivos Mostrados en el Video

### 1. **pubspec.yaml**
**Ubicación:** `pubspec.yaml` (raíz del proyecto)

**¿Qué mostrar?**
```yaml
local_auth: ^2.3.0           # Autenticación biométrica
geolocator: ^10.1.1          # GPS y ubicación
sensors_plus: ^7.0.0         # Sensores (acelerómetro)
```

---

### 2. **Autenticación Biométrica (local_auth)**
**Ubicación:** `lib/features/auth/data/datasources/biometric_datasource.dart`

**Líneas clave a mostrar:**
- **Línea 3:** `import 'package:local_auth/local_auth.dart';`
- **Línea 16:** `final LocalAuthentication _localAuth = LocalAuthentication();`
- **Línea 20-30:** Método `canAuthenticate()`
- **Línea 35-60:** Método `authenticate()` con opciones de autenticación

**¿Qué explicar?**
- Cómo importamos el plugin
- Cómo creamos una instancia
- Cómo se llama el método de autenticación
- Qué parámetros acepta

---

### 3. **GPS y Ubicación (geolocator)**
**Ubicación:** `lib/features/tracking/data/datasources/gps_datasource.dart`

**Líneas clave a mostrar:**
- **Línea 1:** `import 'package:geolocator/geolocator.dart';`
- **Línea 30-50:** Método `getCurrentLocation()` con `Geolocator.getCurrentPosition()`
- **Línea 58-75:** Property `locationStream` con `Geolocator.getPositionStream()`
- **Línea 78-94:** Método `requestPermissions()` automático

**¿Qué explicar?**
- Cómo obtenemos la ubicación actual
- Cómo escuchamos cambios de ubicación en tiempo real
- Cómo el plugin maneja permisos automáticamente

---

### 4. **Sensores - Acelerómetro (sensors_plus)**
**Ubicación:** `lib/features/auth/data/datasources/accelerometer_datasource.dart`

**Líneas clave a mostrar:**
- **Línea 2:** `import 'package:sensors_plus/sensors_plus.dart';`
- **Línea 120-145:** Property `stepStream` con `userAccelerometerEvents`
- **Línea 150-175:** Función `_calculateMagnitude()` que calcula la aceleración
- **Línea 180-210:** Property `fallStream` con filtrado de eventos

**¿Qué explicar?**
- Cómo accedemos al stream del acelerómetro
- Cómo calculamos la magnitud de la aceleración en Dart
- Cómo detectamos caídas filtrando eventos

---

## 📝 Checklist para el Video

- [ ] Video dura máximo 3 minutos
- [ ] Se ve claramente el código en el editor
- [ ] Se muestra pubspec.yaml con los 3 plugins
- [ ] Se muestra cada archivo de datasource
- [ ] Se explica qué hace cada plugin
- [ ] Se menciona la ventaja sobre Platform Channels
- [ ] El audio es claro y audible
- [ ] La resolución es al menos 1080p

---

## 🎤 Puntos Clave a Mencionar

1. **Antes (Platform Channels):**
   - Requería código nativo en Android/Kotlin
   - Requería código nativo en iOS/Swift
   - APIs diferentes en cada plataforma
   - Más difícil de mantener

2. **Después (Plugins):**
   - ✅ APIs unificadas en Dart
   - ✅ Sin código nativo requerido
   - ✅ Mantenimiento automático
   - ✅ Mejor documentación
   - ✅ Más seguro

3. **Los 3 Plugins:**
   - `local_auth` → Huella + Face ID automático
   - `geolocator` → GPS con permisos automáticos
   - `sensors_plus` → Acelerómetro en tiempo real

---

## 📤 Después de Grabar

1. Sube el video a tu plataforma preferida (YouTube, Drive, etc.)
2. Copia el link compartible
3. **Reemplaza `[INSERTA TU LINK AQUÍ]` arriba con tu link**
4. Guarda este archivo
5. ¡Entrega completada!

---

## 📞 Notas Adicionales

- Si necesitas background music, usa royalty-free (Pixabay, YouTube Audio Library)
- Asegúrate de que el código sea legible (aumenta zoom si es necesario)
- Habla claro y lentamente para que se entienda bien
- Si cometes un error, simplemente regresa y vuelve a grabar esa parte

---

**¡Éxito con tu video! 🎬**

Consulta `STUDENT_GUIDE.md` para más detalles sobre los plugins.
