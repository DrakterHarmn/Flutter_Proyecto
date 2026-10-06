import 'package:flutter/services.dart';

abstract interface class LocalDataCipher {
  Future<String> encrypt(String value);
  Future<String> decrypt(String value);
}

class AndroidKeystoreCipher implements LocalDataCipher {
  static const _channel = MethodChannel('renta/secure_storage');

  @override
  Future<String> encrypt(String value) async =>
      await _channel.invokeMethod<String>('encrypt', {'value': value}) ??
      (throw StateError('Android no devolvió el dato cifrado.'));

  @override
  Future<String> decrypt(String value) async =>
      await _channel.invokeMethod<String>('decrypt', {'value': value}) ??
      (throw StateError('Android no devolvió el dato descifrado.'));
}
