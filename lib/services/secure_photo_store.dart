import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';

import 'web_private_storage_stub.dart'
    if (dart.library.js_interop) 'web_private_storage.dart'
    as browser;

class SecurePhotoStore {
  static const _channel = MethodChannel('renta/secure_storage');
  static const maxBytes = 1024 * 1024;

  Future<String> save(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.lengthInBytes > maxBytes) {
      throw ArgumentError('Cada foto debe pesar como máximo 1 MB.');
    }
    if (kIsWeb) return browser.savePhoto(base64Encode(bytes));
    return await _channel.invokeMethod<String>('saveImage', {
          'value': base64Encode(bytes),
        }) ??
        (throw StateError('Android no guardó la foto cifrada.'));
  }

  Future<Uint8List?> read(String? name) async {
    if (name == null || name.isEmpty) return null;
    if (kIsWeb) {
      final value = await browser.readPhoto(name);
      return value == null ? null : Uint8List.fromList(base64Decode(value));
    }
    final value = await _channel.invokeMethod<String>('readImage', {
      'value': name,
    });
    return value == null ? null : Uint8List.fromList(base64Decode(value));
  }

  Future<void> delete(String? name) async {
    if (name == null || name.isEmpty) return;
    if (kIsWeb) return browser.deletePhoto(name);
    await _channel.invokeMethod<bool>('deleteImage', {'value': name});
  }
}
