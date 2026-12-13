import 'package:flutter/services.dart';

/// Canal propio hacia Kotlin (MainActivity.kt → `renta/device`).
class DeviceBattery {
  static const _channel = MethodChannel('renta/device');

  /// Nivel de batería entre 0 y 100, o null si la plataforma no responde
  /// (web, pruebas o un error del sistema).
  static Future<int?> level() async {
    try {
      return await _channel.invokeMethod<int>('getBatteryLevel');
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }
}
