import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'web_private_storage_stub.dart'
    if (dart.library.js_interop) 'web_private_storage.dart'
    as browser;

LocalDataCipher createLocalDataCipher() =>
    kIsWeb ? _BrowserCipher() : AndroidKeystoreCipher();

class _BrowserCipher implements LocalDataCipher {
  @override
  Future<String> encrypt(String value) => browser.encrypt(value);
  @override
  Future<String> decrypt(String value) => browser.decrypt(value);
}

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
