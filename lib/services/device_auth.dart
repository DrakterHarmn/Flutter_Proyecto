import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Resultado de pedir la huella, el rostro o el PIN del dispositivo.
enum DeviceAuthStatus {
  /// El sistema confirmó que es el dueño del teléfono.
  verified,

  /// No hay sensor ni bloqueo de pantalla configurado (o es la versión web).
  unavailable,

  /// El usuario cerró el diálogo.
  cancelled,

  /// La verificación no se completó (bloqueo temporal, error del sistema...).
  failed,
}

@immutable
class DeviceAuthResult {
  const DeviceAuthResult(this.status, [this.message]);
  final DeviceAuthStatus status;
  final String? message;
  bool get verified => status == DeviceAuthStatus.verified;
}

/// Puerta de seguridad local. La huella nunca llega a la app: el sistema
/// operativo la compara en su zona segura y solo devuelve sí o no.
abstract class DeviceAuth {
  /// Se puede reemplazar en las pruebas. Dentro de `flutter test` no hay
  /// sensor real y el plugin nunca respondería, así que se usa uno inactivo.
  static DeviceAuth instance = _runningTests
      ? const UnavailableDeviceAuth()
      : LocalDeviceAuth();

  static bool get _runningTests =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  Future<DeviceAuthResult> verify(String reason);
}

/// Equivale a un teléfono sin bloqueo de pantalla.
class UnavailableDeviceAuth implements DeviceAuth {
  const UnavailableDeviceAuth();
  @override
  Future<DeviceAuthResult> verify(String reason) async =>
      const DeviceAuthResult(
        DeviceAuthStatus.unavailable,
        'La verificación no está disponible en esta plataforma.',
      );
}

class LocalDeviceAuth implements DeviceAuth {
  LocalDeviceAuth([LocalAuthentication? auth])
    : _auth = auth ?? LocalAuthentication();
  final LocalAuthentication _auth;

  @override
  Future<DeviceAuthResult> verify(String reason) async {
    if (kIsWeb) {
      return const DeviceAuthResult(
        DeviceAuthStatus.unavailable,
        'La verificación con huella solo está disponible en la app móvil.',
      );
    }
    try {
      if (!await _auth.isDeviceSupported()) {
        return const DeviceAuthResult(
          DeviceAuthStatus.unavailable,
          'Este dispositivo no permite verificar con huella ni PIN.',
        );
      }
      final ok = await _auth.authenticate(
        localizedReason: reason,
        // También acepta el PIN o patrón del teléfono.
        biometricOnly: false,
      );
      return ok
          ? const DeviceAuthResult(DeviceAuthStatus.verified)
          : const DeviceAuthResult(
              DeviceAuthStatus.failed,
              'No se pudo verificar tu identidad.',
            );
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout => const DeviceAuthResult(
          DeviceAuthStatus.cancelled,
          'Verificación cancelada.',
        ),
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricsEnrolled ||
        LocalAuthExceptionCode.noBiometricHardware => const DeviceAuthResult(
          DeviceAuthStatus.unavailable,
          'Configura un PIN o una huella en el teléfono para usar esta opción.',
        ),
        _ => DeviceAuthResult(
          DeviceAuthStatus.failed,
          'No se pudo verificar tu identidad (${error.code.name}).',
        ),
      };
    } on MissingPluginException {
      return const DeviceAuthResult(
        DeviceAuthStatus.unavailable,
        'La verificación no está disponible en esta plataforma.',
      );
    } on PlatformException catch (error) {
      // Pigeon responde así cuando no hay código nativo (pruebas, escritorio).
      if (error.code == 'channel-error') {
        return const DeviceAuthResult(
          DeviceAuthStatus.unavailable,
          'La verificación no está disponible en esta plataforma.',
        );
      }
      return DeviceAuthResult(
        DeviceAuthStatus.failed,
        'No se pudo verificar tu identidad (${error.code}).',
      );
    }
  }
}
