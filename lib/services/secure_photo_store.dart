import 'dart:convert';

import 'package:flutter/services.dart';

class SecurePhotoStore {
  static const _channel = MethodChannel('renta/secure_storage');
  static const maxBytes = 1024 * 1024;

  Future<String> save(Uint8List bytes) async {
    if (bytes.isEmpty || bytes.lengthInBytes > maxBytes) {
      throw ArgumentError('Cada foto debe pesar como máximo 1 MB.');
    }
    return await _channel.invokeMethod<String>('saveImage', {
          'value': base64Encode(bytes),
        }) ??
        (throw StateError('Android no guardó la foto cifrada.'));
  }

  Future<Uint8List?> read(String? name) async {
    if (name == null || name.isEmpty) return null;
    final value = await _channel.invokeMethod<String>('readImage', {
      'value': name,
    });
    return value == null ? null : Uint8List.fromList(base64Decode(value));
  }

  Future<void> delete(String? name) async {
    if (name == null || name.isEmpty) return;
    await _channel.invokeMethod<bool>('deleteImage', {'value': name});
  }
}
