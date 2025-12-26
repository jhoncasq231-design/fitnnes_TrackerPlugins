//lib\features\auth\data\datasources\biometric_datasource.dart

import 'package:local_auth/local_auth.dart';
import '../../domain/entities/auth_result.dart';

/// DataSource para autenticación biométrica usando el plugin local_auth
/// - Utiliza el plugin oficial de Flutter para autenticación biométrica
/// - Soporta huella dactilar, reconocimiento facial y PIN
abstract class BiometricDataSource {
  Future<bool> canAuthenticate();
  Future<AuthResult> authenticate();
}

class BiometricDataSourceImpl implements BiometricDataSource {
  /// Instancia del plugin local_auth
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  Future<bool> canAuthenticate() async {
    try {
      // Verificar si el dispositivo tiene soporte para biometría
      final canAuthenticateWithBiometrics = await _localAuth.canCheckBiometrics;

      return canAuthenticateWithBiometrics;
    } catch (e) {
      print('Error verificando biometría: $e');
      return false;
    }
  }

  @override
  Future<AuthResult> authenticate() async {
    try {
      // Obtener métodos de autenticación disponibles
      final availableBiometrics = await _localAuth.getAvailableBiometrics();

      // Validar que hay al menos un método disponible
      if (availableBiometrics.isEmpty) {
        return AuthResult(
          success: false,
          message: 'No hay métodos biométricos disponibles',
        );
      }

      // Realizar autenticación biométrica
      final isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Autentícate para acceder a la aplicación',
        options: const AuthenticationOptions(
          stickyAuth: true, // Mantener autenticación si la app se minimiza
          biometricOnly: true, // Solo usar biometría, no PIN
        ),
      );

      return AuthResult(
        success: isAuthenticated,
        message:
            isAuthenticated ? 'Autenticación exitosa' : 'Autenticación fallida',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Error: $e',
      );
    }
  }
}
